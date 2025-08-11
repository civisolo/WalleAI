#!/usr/bin/env python
# coding: utf-8
import datetime

import numpy as np
import openai
import pandas as pd
import pickle
import tiktoken
from numpy import ndarray
import argparse
import os

COMPLETIONS_MODEL = "text-davinci-003"
# COMPLETIONS_MODEL = "text-ada-001"
# COMPLETIONS_MODEL = "text-curie-001"



EMBEDDING_MODEL = "text-embedding-ada-002"

openai.api_key = os.environ.get("OPENAI_API_KEY")


# We preprocess the document sections by creating an embedding vector for each section. An embedding is a vector of
# numbers that helps us understand how semantically similar or different the texts are. The closer two embeddings are
# to each other, the more similar are their contents. See the [documentation on OpenAI embeddings](
# https://beta.openai.com/docs/guides/embeddings) for more information.
#
# This indexing stage can be executed offline and only runs once to precompute the indexes for the dataset so that
# each piece of content can be retrieved later. Since this is a small example, we will store and search the
# embeddings locally. If you have a larger dataset, consider using a vector search engine like [Pinecone](
# https://www.pinecone.io/) or [Weaviate](https://github.com/semi-technologies/weaviate) to power the search.

# In[6]:


def get_embedding(text: str, model: str = EMBEDDING_MODEL) -> list[float]:
    result = openai.Embedding.create(
        model=model,
        input=text
    )
    # print("消耗次数：", result["usage"]["total_tokens"], "")
    return result["data"][0]["embedding"]


def compute_doc_embeddings(df: pd.DataFrame) -> dict[tuple[str, str], list[float]]:
    """
    Create an embedding for each row in the dataframe using the OpenAI Embeddings API.

    Return a dictionary that maps between each embedding vector and the index of the row that it corresponds to.
    """
    # for idx, r in df.iterrows():
    #     print("正在处理第", idx, "行")
    #     print("正在处理的内容：", r.review)
    return {
        idx: get_embedding(r.review) for idx, r in df.iterrows()
    }


def save_embeddings(embeddings: dict[tuple[str, str], list[float]]) -> None:
    """
    Save the document embeddings and their keys to a CSV.

    fname is the path to a CSV with exactly these named columns:
        "id", "asin", "0", "1", ... up to the length of the embedding vectors.
    """
    # 创建DataFrame并指定列名
    df1 = pd.DataFrame.from_dict(embeddings, orient='index', columns=[*range(6)])

    # 将行名拆分为id和asin两列
    df1[['id', 'asin']] = pd.DataFrame(df1.index.tolist(), index=df1.index)

    # 重新排列列的顺序
    df1 = df1[['id', 'asin', *range(6)]]
    title = list(embeddings.items())[0][0]
    df1.to_csv(title[1]+"_"+title[0]+"_embeddings.csv", index_label="id")


def load_embeddings(fname: str) -> dict[str, list[float]]:
    """
    Read the document embeddings and their keys from a CSV.

    fname is the path to a CSV with exactly these named columns:
        "title", "heading", "0", "1", ... up to the length of the embedding vectors.
    """

    df = pd.read_csv(fname, header=0)
    max_dim = max([int(c) for c in df.columns if c != "id"])
    return {
        r.id: [r[str(i)] for i in range(max_dim + 1)] for _, r in df.iterrows()
    }


# # 2) Find the most similar document embeddings to the question embedding
#
# At the time of question-answering, to answer the user's query we compute the query embedding of the question and
# use it to find the most similar document sections. Since this is a small example, we store and search the
# embeddings locally. If you have a larger dataset, consider using a vector search engine like [Pinecone](
# https://www.pinecone.io/) or [Weaviate](https://github.com/semi-technologies/weaviate) to power the search.


def vector_similarity(x: list[float], y: list[float]) -> ndarray:
    """
    Returns the similarity between two vectors.

    Because OpenAI Embeddings are normalized to length 1, the cosine similarity is the same as the dot product.
    """
    return np.dot(np.array(x), np.array(y))


def order_document_sections_by_query_similarity(query: str, contexts: dict[(str, str), np.array]) -> list[
    (float, (str, str))]:
    """
    Find the query embedding for the supplied query, and compare it against all of the pre-calculated document embeddings
    to find the most relevant sections.

    Return the list of document sections, sorted by relevance in descending order.
    """
    query_embedding = get_embedding(query)

    document_similarities = sorted([
        (vector_similarity(query_embedding, doc_embedding), doc_index) for doc_index, doc_embedding in contexts.items()
    ], reverse=True)

    return document_similarities


# # 3) Add the most relevant document sections to the query prompt
#
# Once we've calculated the most relevant pieces of context, we construct a prompt by simply prepending them to the
# supplied query. It is helpful to use a query separator to help the model distinguish between separate pieces of text.


MAX_SECTION_LEN = 500
SEPARATOR = "\n* "
ENCODING = "gpt2"  # encoding for text-davinci-003

encoding = tiktoken.get_encoding(ENCODING)
separator_len = len(encoding.encode(SEPARATOR))


# In[14]:
def length_of_tokenized_text(text: str) -> int:
    return len(encoding.encode(text))


def construct_prompt(question: str, context_embeddings: dict, df: pd.DataFrame) -> str:
    """
    Fetch relevant
    """
    most_relevant_document_sections = order_document_sections_by_query_similarity(question, context_embeddings)

    chosen_sections = []
    chosen_sections_len = 0
    chosen_sections_indexes = []

    for _, section_index in most_relevant_document_sections:
        # Add contexts until we run out of space.
        document_section = df.loc[section_index]

        chosen_sections_len += length_of_tokenized_text(document_section.review) + separator_len
        if chosen_sections_len > MAX_SECTION_LEN:
            break

        chosen_sections.append(SEPARATOR + document_section.review.replace("\n", " "))
        chosen_sections_indexes.append(str(section_index))

    # Useful diagnostic information
    # print(f"Selected {len(chosen_sections)} document sections:")
    # print("\n".join(chosen_sections_indexes))

    header = """Answer the question as truthfully as possible using the provided context, and if the answer is not 
    contained within the text below, say "I don't know."\n\nContext:\n """

    return header + "".join(chosen_sections) + "\n\n Q: " + question + "\n A:"


# We have now obtained the document sections that are most relevant to the question. As a final step, let's put it
# all together to get an answer to the question.
#
# # 4) Answer the user's question based on the context.


COMPLETIONS_API_PARAMS = {
    # We use temperature of 0.0 because it gives the most predictable, factual answer.
    "temperature": 0.0,
    "max_tokens": 1000,
    "model": COMPLETIONS_MODEL,
}


# In[17]:


def answer_query_with_context(
        query: str,
        df: pd.DataFrame,
        document_embeddings: dict[(str, str), np.array],
        show_prompt: bool = False
) -> str:
    prompt = construct_prompt(
        query,
        document_embeddings,
        df
    )

    if show_prompt:
        print(prompt)

    response = openai.Completion.create(
        prompt=prompt,
        **COMPLETIONS_API_PARAMS
    )

    return response["choices"][0]["text"].strip(" \n")


# By combining the Embeddings and Completions APIs, we have created a question-answering model which can answer
# questions using a large base of additional knowledge. It also understands when it doesn't know the answer!


# 运行入口
if __name__ == '__main__':
    # 输出当前时间
    # print(datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S'))

    # 0. 获取输入参数
    parser = argparse.ArgumentParser()
    parser.add_argument("-p", "--path", type=str, help="path to the data file")

    args = parser.parse_args()
    path = args.path

    # 1. 读取数据
    df = pd.read_csv(path)
    df = df[['id','rating', 'review']]

    df = df.set_index("id")

    # print(f"{len(df)} rows in the data.")
    # 2. 计算文档向量
    document_embeddings = compute_doc_embeddings(df)

    # save_embeddings(document_embeddings)
    # 3. 问答
    query = "用中文，告诉我这是一个什么产品，并整理出1到20条的功能和特点。并通过评论总结出详细的1到20条优点，1到20条缺点。输出格式为:\n产品：\n功能:\n特点:\n产品描述：\n优点：\n缺点:\n"
    answer = answer_query_with_context(query, df, document_embeddings)
    print(f"\nQ:{query}\nA: {answer}\n")

