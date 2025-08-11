from llama_index import SimpleDirectoryReader, GPTSimpleVectorIndex, LLMPredictor, \
    PromptHelper, QuestionAnswerPrompt, \
    OpenAIEmbedding, download_loader
from langchain import OpenAI
from langchain.chat_models import ChatOpenAI
from langchain.callbacks.base import CallbackManager, BaseCallbackHandler
import os
import json
from queue import Queue
import threading
import logging
import sys

logging.basicConfig(stream=sys.stdout, level=logging.DEBUG)
logging.getLogger().addHandler(logging.StreamHandler(stream=sys.stdout))
# logging.getLogger().setLevel(logging.DEBUG)
BeautifulSoupWebReader = download_loader("BeautifulSoupWebReader")


class CustomCallBackHandler(BaseCallbackHandler):
    queue: Queue

    def __init__(self, queue: Queue):
        self.queue = queue

    """Callback handler for streaming. Only works with LLMs that support streaming."""

    def on_llm_start(
            self, serialized, prompts, **kwargs
    ) -> None:
        """Run when LLM starts running."""

    def on_llm_new_token(self, token: str, **kwargs) -> None:
        """Run on new LLM token. Only available when streaming is enabled."""
        self.queue.put(token)
        # print(token)

    def on_llm_end(self, response, **kwargs) -> None:
        """Run when LLM ends running."""

    def on_llm_error(
            self, error, **kwargs
    ) -> None:
        """Run when LLM errors."""

    def on_chain_start(
            self, serialized, inputs, **kwargs
    ) -> None:
        """Run when chain starts running."""

    def on_chain_end(self, outputs, **kwargs) -> None:
        """Run when chain ends running."""

    def on_chain_error(
            self, error, **kwargs
    ) -> None:
        """Run when chain errors."""

    def on_tool_start(
            self, serialized, input_str: str, **kwargs
    ) -> None:
        """Run when tool starts running."""

    def on_agent_action(self, action, **kwargs):
        """Run on agent action."""
        pass

    def on_tool_end(self, output: str, **kwargs) -> None:
        """Run when tool ends running."""

    def on_tool_error(
            self, error, **kwargs
    ) -> None:
        """Run when tool errors."""

    def on_text(self, text: str, **kwargs) -> None:
        """Run on arbitrary text."""

    def on_agent_finish(self, finish, **kwargs) -> None:
        """Run on agent end."""


def read_file(directory_path, out_file_path):
    return save_data(load_data("file", directory_path=directory_path), out_file_path)


def read_url(url, out_file_path):
    return save_data(load_data("url", url=url), out_file_path)


def save_data(documents, out_file_path):
    if os.environ.get("OPENAI_API_KEY") is None:
        os.environ["OPENAI_API_KEY"] = ""
    # set chunk size limit
    chunk_size_limit = 1000

    embed_model = OpenAIEmbedding()
    index = GPTSimpleVectorIndex(
        documents, embed_model=embed_model, chunk_size_limit=chunk_size_limit
    )

    index.save_to_disk(out_file_path)

    return embed_model.last_token_usage


def load_data(type1, **args):
    if type1 == "file":
        return SimpleDirectoryReader(args['directory_path']).load_data()
    elif type1 == "url":
        loader = BeautifulSoupWebReader()
        return loader.load_data(urls=[args['url']])


def ask_question(file_path, query_str):
    if os.environ.get("OPENAI_API_KEY") is None:
        os.environ["OPENAI_API_KEY"] = ""
    if query_str.endswith("介绍一下"):
        query_str = query_str.replace("介绍一下", "根据文档的具体内容，为我总结提炼一下这个文档的主要内容，字数至少300字, "
                                                  "并总结5-10个可以提问的问题。问题的输出格式为：/n你可以向我提问，例如：/n1./n...")

    print("query_str", query_str)
    # set maximum input size
    max_input_size = 4096
    # set number of output tokens
    num_outputs = 2000
    # set maximum chunk overlap
    max_chunk_overlap = 20
    # set chunk size limit
    chunk_size_limit = 500
    prompt_helper = PromptHelper(max_input_size, num_outputs, max_chunk_overlap)

    # define LLM
    q = Queue()
    cm = ChatOpenAI(
        streaming=True,
        temperature=0.5,
        max_tokens=num_outputs,
        callback_manager=CallbackManager([CustomCallBackHandler(queue=q)]), verbose=True)
    llm_predictor = LLMPredictor(llm=cm)
    index = GPTSimpleVectorIndex.load_from_disk(file_path, llm_predictor=llm_predictor, prompt_helper=prompt_helper)
    QA_PROMPT_TMPL = (
        "We have provided context information below. \n"
        "---------------------\n"
        "{context_str}"
        "\n---------------------\n"
        "你是一个帮我阅读和内容摘要的工具，会回复我基于内容的答案，如果我和你交流不包含在内容中的问题，你可以"
        "回答我去哪里寻找答案，请一步一步思考并解答，请用Markdown格式输出这个问题的答案: {query_str}, \n"
    )
    QA_PROMPT = QuestionAnswerPrompt(QA_PROMPT_TMPL)
    embed_model = OpenAIEmbedding()
    try:
        def query():

            response = index.query(query_str, response_mode="default", prompt_helper=prompt_helper,
                                   use_async=True, text_qa_template=QA_PROMPT, embed_model=embed_model)
            token = llm_predictor.last_token_usage + embed_model.last_token_usage
            q.put("[END]%s" % str(token))
            print(response)

        t = threading.Thread(target=query)
        t.start()

        while True:
            data = q.get()
            result = {"sources": [], "choices": [{"text": data}]}
            if data.startswith("[END]"):
                print("stream end!"+data)

                yield 'data: [DONE]%s' % data.split("[END]")[1]
                break
            yield 'data: %s' % json.dumps(result)

    except Exception as e:
        print(e)
        yield 'data: [ERROR]'
