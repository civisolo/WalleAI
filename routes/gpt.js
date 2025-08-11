/* eslint-disable no-unused-vars */
var express = require("express");
var router = express.Router();
var DB = require("../db.js");
var Utils = require("../utils.js");
const rateLimit = require("express-rate-limit");
const axios = require("axios");
var sha1 = require("sha1");
const jwt = require("jsonwebtoken");
var moment = require("moment");
const path = require("path");
const fs = require("fs");
var utility = require("utility");
const _ = require("lodash");
require("dotenv").config({ path: `.env.local` });

const { get_encoding, encoding_for_model } = require("@dqbd/tiktoken");
const HttpsProxyAgent = require("https-proxy-agent");
const OpenAI = require("openai");
const _apiKey = process.env.OPENAI_API_KEY;
if (!_apiKey) {
  console.warn("[WARN] OPENAI_API_KEY 未设置，相关接口将不可用。");
}
const configuration = {
  apiKey: _apiKey,
};
var serverAddress = "https://wallebot.co";
if (process.env.NODE_ENV == "development") {
  configuration.httpAgent = new HttpsProxyAgent.HttpsProxyAgent(
    "http://127.0.0.1:10809"
  );
  serverAddress = "http://127.0.0.1:8009";
}
const openai = new OpenAI(configuration);

const { ChatOpenAI } = require("langchain/chat_models/openai");
const {
  BufferMemory,
  CombinedMemory,
  ConversationTokenBufferMemory,
} = require("langchain/memory");
const { OpenAIAgentTokenBufferMemory } = require("langchain/agents/toolkits");
const {
  ConversationChain,
  loadSummarizationChain,
} = require("langchain/chains");
const { PDFLoader } = require("langchain/document_loaders/fs/pdf");
const {
  PuppeteerWebBaseLoader,
} = require("langchain/document_loaders/web/puppeteer");
var { JSDOM } = require('jsdom');
var { Readability } = require('@mozilla/readability');
const { RecursiveCharacterTextSplitter } = require("langchain/text_splitter");
const { HNSWLib } = require("langchain/vectorstores/hnswlib");
const { OpenAIEmbeddings } = require("langchain/embeddings/openai");
const {
  RunnableBranch,
  RunnableSequence,
} = require("langchain/schema/runnable");
const { PromptTemplate } = require("langchain/prompts");
const { StringOutputParser } = require("langchain/schema/output_parser");
const { LLMChain } = require("langchain/chains");
const { formatDocumentsAsString } = require("langchain/util/document");

const { HumanMessage } = require("langchain/schema");
const { MongoClient, ObjectId } = require("mongodb");
const mongoose = require("mongoose");
const {
  ChatPromptTemplate,
  MessagesPlaceholder,
} = require("langchain/prompts");
const {
  MongoDBChatMessageHistory,
} = require("langchain/stores/message/mongodb");

const mongodbUrl = process.env.MONGODB_URL || "mongodb://localhost:27017/wordfurry";
const client = new MongoClient(mongodbUrl);

var AipContentCensorClient = require("baidu-aip-sdk").contentCensor;
// 设置APPID/AK/SK
const APP_ID = process.env.BAIDU_APP_ID;
const API_KEY = process.env.BAIDU_API_KEY;
const SECRET_KEY = process.env.BAIDU_SECRET_KEY;
var aipContentCensorClient = new AipContentCensorClient(
  APP_ID,
  API_KEY,
  SECRET_KEY
);

const embedModel = new OpenAIEmbeddings({
  openAIApiKey: _apiKey,
  configuration,
  modelName:"text-embedding-3-small",
});

// DALL·E 3	Standard	1024×1024	$0.040 / image
const DALLE3_TOKEN_COUNT = 1000;
const VISION_TOKEN_COUNT = 2000;
const GPT4_PRICE_PER_TOKEN = 10;
const DALLE3_PRICE_PER_TOKEN = 15;
const VISION_PRICE_PER_TOKEN = 10;

const questionGeneratorTemplate =
  PromptTemplate.fromTemplate(`Given the following conversation and a follow up question, rephrase the follow up question to be a standalone question. Use {language} output.
----------------
CHAT HISTORY: {chatHistory}
----------------
FOLLOWUP QUESTION: {question}
----------------
Standalone question:`);
const questionPrompt = PromptTemplate.fromTemplate(
  `You are an expert researcher. Use the following pieces of context to answer the question at the end.
  If you don't know the answer, just say you don't know. DO NOT try to make up an answer.
  If the question is not related to the context or chat history, politely respond that you are tuned to only answer questions that are related to the context. use {language} output.
----------------
CHAT HISTORY: {chatHistory}
----------------
CONTEXT: {context}
----------------
QUESTION: {question}
----------------
Helpful Answer:`
);

router.post("/langgen", async (req, res) => {
  await client.connect();
  res.setHeader("Cache-Control", "no-cache");
  res.setHeader("Content-Type", "text/event-stream");
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Connection", "keep-alive");
  res.setHeader("X-Accel-Buffering", "no");
  res.flushHeaders(); // flush the headers to establish SSE with client

  const user = await DB.checkUserById(req.headers.authorization);
  console.log(user);

  // console.log(req.body.room_id, mongoose.isValidObjectId(req.body.room_id));

  if (
    req.body.prompt != "" &&
    req.body.title != "" &&
    user.email != "" &&
    req.body.room_id != ""
  ) {
    // 检查敏感词
    try {
      const result = await aipContentCensorClient.textCensorUserDefined(
        req.body.prompt
      );
      if (result.conclusionType == 2) {
        res.write(`不要输入敏感词，请重新提问\n\n\r\r`);
        res.end();
        return;
      }
    } catch (e) {
      console.log("censor error", e);
    }
    const sessionId = req.body.room_id;

    var model;
    switch (req.body.model) {
      case "gpt":
      case "gpt3.5":
        model = "gpt-3.5-turbo";
        break;
      case "gpt4":
        model = "gpt-4o";
        break;
      case "dalle":
      case "dalle3":
        model = "dall-e-3";
        break;
      case "assitant":
        model = "davinci";
        break;
      case "vision":
        model = "gpt-4-vision-preview";
        break;
      default:
        model = "gpt-3.5-turbo";
        break;
    }

    if (model == "dall-e-3") {
      // 判断一下剩余token够不够生成图片
      if (user.tokens - user.tokensOfUse < DALLE3_TOKEN_COUNT * DALLE3_PRICE_PER_TOKEN) {
        res.write(`你的token不足，请充值\n\n\r\r`);
        res.end();
        return;
      }
      try {
        const image = await openai.images.generate({
          model: model,
          prompt: req.body.prompt,
          size: "1024x1024",
          n: 1
        });

        // let url = "https://wallebot.co/dalle3/1e986d4e2bf04a98638ee655e0944399.png";
        let url = image.data[0].url;
        // 下载图片到public/dalle3
        const fileName = await download(url);
        // let fileName = "4e046e41d51d38a7f0417ebff30d89a8.png"
        let originalFile = serverAddress + "/dalle3/" + fileName;
        let compressFile = serverAddress + "/dalle3/compress/" + fileName;
        let file = {
          o: originalFile,
          c: compressFile
        };
        res.write("![Image]" + JSON.stringify(file));

        await updateToken(user, 0, "dalle3");
        var endstring = `\n\n\r\r`;
        res.write(endstring);
        res.end();
        return;
      } catch (err) {
        console.log(err);
        if(err.code && err.code == "content_policy_violation"){
          res.write(`不要输入敏感词，请重新提问\n\n\r\r`);
          res.end();
          return;
        }
        res.write(`服务器维护中(500)。。。\n\n\r\r`);
        res.end();
        return;
      }
    }
    // visoin
    if (model == "gpt-4-vision-preview") {
      // 对base64图片进行处理，获取长宽，等比例缩放，长为512
      let base64 = await Utils.resizeImage(req, res);
      let tokenCount = req.body.prompt.length;
      const llm = new ChatOpenAI(
        {
          openAIApiKey: _apiKey,
          modelName: model,
          maxTokens: 4096,
          streaming: true,
        },
        configuration
      );
      const message = new HumanMessage({
        content: [
          {
            type: "text",
            text: req.body.prompt,
          },
          {
            type: "image_url",
            image_url: {
              url: base64,
              detail: "high",
            },
          },
        ],
      });
      const result = await llm.stream([message]);
      for await (const chunk of result) {
        if (chunk.content) {
          res.write(chunk.content);
          tokenCount = tokenCount + chunk.content.trim().length;
        }
      }

      await updateToken(
        user,
        tokenCount,
        "vision",
      );
      // const res1 = await llm.invoke([message]);
      // console.log({ res1 });
      // res.write(res1.content);
      let endstring = `\n\n\r\r`;
      res.write(endstring);
      res.end();
      return;
    }
    const language =
      req.body.language != null && req.body.language != ""
        ? req.body.language
        : "English";
    const role =
      req.body.role != null && req.body.role != ""
        ? req.body.role
        : "The following is a friendly conversation between a human and an AI. The AI is talkative and provides lots of specific details from its context. If the AI does not know the answer to a question, it truthfully says it does not know.\nUse " +
          language +
          "output. \nLet us step by step thinking.\nKnowledge cutoff: " +
          moment().subtract(365, "days").calendar() +
          " Current date: " +
          moment().format("MMMM Do YYYY");

    const llm = new ChatOpenAI(
      {
        openAIApiKey: _apiKey,
        modelName: model,
        temperature: 0.9,
        stop: "\n\n\r\r",
        streaming: true,
      },
      configuration
    );

    const chatHistoryCollection = client
      .db("wordfurry")
      .collection("chatHistory");
    const historyMaxTokenLimit = 10000;
    const chatHistoryMemory = new ConversationTokenBufferMemory({
      memoryKey: "chatHistory",
      llm: llm,
      maxTokenLimit: historyMaxTokenLimit,
      inputKey: "input",
      returnMessages: true,
      chatHistory: new MongoDBChatMessageHistory({
        collection: chatHistoryCollection,
        sessionId,
      }),
    });
    // 修剪聊天历史
    await prunesChatHistory(llm, chatHistoryMemory, historyMaxTokenLimit);
    // 根据roomId找有没有文件，有文件，根据文件回答问题。
    const files = await DB.findFileByRoomId(sessionId);
    if (files.length > 0) {
      console.log("files:", files);
      const loadedVectorStore = await HNSWLib.load(
        path.join(files[0].path, "vector"),
        embedModel
      );
      const retriever = loadedVectorStore.asRetriever();

      const chain = RunnableSequence.from([
        {
          question: (input) => input.question,
          chatHistory: async (input) => {
            const savedMemory = await chatHistoryMemory.loadMemoryVariables({});
            const hasHistory = savedMemory.chatHistory.length > 0;
            return hasHistory ? savedMemory.chatHistory : null;
          },
          context: async (input) => {
            const relevantDocs = await retriever.getRelevantDocuments(
              input.question
            );
            return relevantDocs;
          },
        },
        (input) =>
          performQuestionAnswering(
            input,
            llm,
            res,
            user,
            req.body.model,
            language,
            chatHistoryMemory
          ),
      ]);
      const stream = await chain.stream({
        question: req.body.prompt,
      });
      return;
    }
    var msgs = [
      ["system", role],
      new MessagesPlaceholder("chatHistory"),
      ["human", "{input}"],
    ];
    const chatPrompt = ChatPromptTemplate.fromMessages(msgs);
    // console.log(await chatHistoryMemory.chatHistory.getMessages());

    try {
      var optional = {
        llm: llm,
        prompt: chatPrompt,
        memory: chatHistoryMemory,
      };
      const chain = new ConversationChain(optional);

      const stream = await chain.predict(
        { input: req.body.prompt },
        chainCallbacks(res, user, req.body.model)
      );

      console.log({ stream });
    } catch (err) {
      if (err.code == "context_length_exceeded") {
        await chatHistoryMemory.chatHistory.clear();
        let endstring = `context length exceeded \n\n\r\r`;
        res.write(endstring);
        res.end();
      }
      console.log(err);
    }
  } else {
    res.write(`服务器维护中(非法请求)。。。\n\n\r\r`);
    res.end();
    return;
  }
});

router.post("/summary", async (req, res) => {
  res.setHeader("Cache-Control", "no-cache");
  res.setHeader("Content-Type", "text/event-stream");
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Connection", "keep-alive");
  res.setHeader("X-Accel-Buffering", "no");
  res.flushHeaders();
  try {
    if (!req.headers.authorization) {
      res.status(401).json({
        statusCode: 401,
        msg: "缺少token",
        data: null,
      });
      return;
    }
    const user = await DB.checkUserById(req.headers.authorization);
    if (!user) {
      res.status(401).json({
        statusCode: 401,
        msg: "用户不存在",
        data: null,
      });
      return;
    }
    var id = req.headers.authorization;
    var url = req.body.url;
    var file = req.body.file;
    var fileName = req.body.fileName;
    var reGenerate = req.body.reGenerate;
    const sessionId = req.body.room_id;
    var docs = null;
    var md5Name = "";
    const textSplitter = new RecursiveCharacterTextSplitter({
      chunkSize: 1000,
    });
    var reGenerateFile = null;
    if(reGenerate){
      const files = await DB.findFileByRoomId(sessionId);
      if(files.length > 0) {
        let type = files[0].type;
        file = type == "url" ? false : true;
        fileName = files[0].name.split("_" + id)[0];
        hash = files[0].hash;
        url = files[0].url;
        reGenerateFile = files[0];
      }
    }
    
    // 判断 url 或 文件 是不是被处理过
    // 如果处理过，直接返回结果
    if (file) {
      md5Name = utility.md5(fileName);
      var filePath = "";
      if(reGenerateFile){
        filePath = reGenerateFile.path + "/original/" + md5Name + "." + fileName.split(".").pop();
        await DB.deleteFileById(reGenerateFile._id);
      }else{
        var { hash, filePath: f } = Utils.saveFile(id, fileName, md5Name, file);
        filePath = f;
        var fileInDb = await DB.getFileWithHash(hash);
        console.log("fileInDb:", fileInDb);
        if (fileInDb) {
          await DB.renewFile(id, fileName + "_" + id, fileInDb, req.body.room_id);
          fileInDb.name = fileName;
          fileInDb.ldate = new Date();
          let summary = fileInDb.summary;
          for (let s of summary) {
            await new Promise((resolve) => {
              setTimeout(() => {
                res.write(s);
                resolve();
              }, 50);
            });
          }
          let endstring = `\n\n\r\r`;
          res.write(endstring);
          res.end();
          return;
        }
      }
      const loader = new PDFLoader(filePath);

      docs = await loader.load();
      if (docs.length == 0) {
        res.write(`请选择有内容的pdf文件\n\n\r\r`);
        res.end();
        return;
      }
      docs = await textSplitter.splitDocuments(docs);
      console.log("分块完成。。。。");
    } else {
      if(reGenerateFile){
        await DB.deleteFileById(reGenerateFile._id);
      }else{
        var urlInDb = await DB.findUrl(id, url);
        if (urlInDb) {
          console.log(urlInDb);
          var doc = await DB.renewUrl(id, url, req.body.room_id);
          if (urlInDb.name.indexOf(id) != -1) {
            urlInDb.name = urlInDb.name.split("_" + id)[0];
          }
          let summary = doc.summary;
          for (let s of summary) {
            await new Promise((resolve) => {
              setTimeout(() => {
                res.write(s);
                resolve();
              }, 50);
            });
          }
          let endstring = `\n\n\r\r`;
          res.write(endstring);
          res.end();
          return;
        }
      }
      // In this example, we use a `MapReduceDocumentsChain` specifically prompted to summarize a set of documents.
      var text = req.body.content;
      
      if(text == url){
        text = "";
      }

      try {
        md5Name = Utils.md5Url(url);
      } catch (e) {
        console.log({ e });
        res.write(`url不合法\n\n\r\r`);
        res.end();
        return;
      }
      // 分割
      if (text == null || text == "") {
        const loader = new PuppeteerWebBaseLoader(url, {
          launchOptions: {
            headless: "new",
            args: ["--no-sandbox"],
          },
          gotoOptions: {
            waitUntil: "networkidle0",
          },
          async evaluate(page, browser) {
            const result = await page.evaluate(() => document.body.innerHTML);
            var doc = new JSDOM(result, {
              url: url
            });
            let reader = new Readability(doc.window.document);
            let article = reader.parse();
            await browser.close();
            let articleText = "";
            if(article.excerpt){
              articleText = article.excerpt + "; ";
            }
            if(article.title){
              articleText = articleText + article.title + "; ";
            }
            if(article.textContent){
              articleText = articleText + article.textContent;
            }
            return articleText || result;
          },
        });

        docs = await loader.load();
        docs = await textSplitter.splitDocuments(docs);
        docs = docs.filter((doc) => doc.pageContent != undefined);

        // console.log({ docs });
      } else {
        docs = await textSplitter.createDocuments([text]);
      }
    }
    const dir = Utils.createDir(id, md5Name);
    if(!reGenerate){
      console.log("对块embed，并存到数据库");
      // 存到向量数据库
      const vectorStore = await HNSWLib.fromDocuments(docs, embedModel);
      const vectorDir = path.join(dir, "vector");
      await vectorStore.save(vectorDir);
      console.log("向量保存完成，开始总结。。。。");
    }

    const model = new ChatOpenAI(
      {
        openAIApiKey: _apiKey,
        modelName: "gpt-3.5-turbo",
        temperature: 0,
      },
      configuration
    );
    const formatDocs = (documents) => {
      const formattedDocs = [];
      for (const doc of documents) {
        formattedDocs.push(doc.pageContent);
      }
      return formattedDocs.join("\n\n");
    };

    const tokenOfDocs = await model.getNumTokens(formatDocs(docs));
    await updateToken(
      user,
      tokenOfDocs,
      "embed",
    );
    const llm = new ChatOpenAI(
      {
        openAIApiKey: _apiKey,
        modelName: "gpt-4o",
        streaming: true,
        temperature: 0,
        callbacks: chainCallbacks(res, user, "gpt3.5"),
      },
      configuration
    );
    let prompt = new PromptTemplate({
      template: `Write a concise summary of the following. Use {language} output.
----------------
{text}
----------------
Total output will be a summary of the text and three example questions the user could ask and answer of the text .
CONCISE SUMMARY AND QUESTIONS:`,
      inputVariables: ["text", "language"],
    });
    let combinePrompt = new PromptTemplate({
      template: `Write a concise summary of the following. Pay attention to distinguishing between summary and questions. Use {language} output. Be careful not to repeat the output, only output the summary and questions.
----------------
{text}
----------------
Total output will be a summary of the text and three example questions the user could ask and answer of the text,
the format is: "Document summary:/n/n SUMMARY /n Questions that may interest you:", the text of format need use {language} output.`, 
      inputVariables: ["text", "language"],
    });
    // This convenience function creates a document chain prompted to summarize a set of documents.
    const chain = loadSummarizationChain(model, {
      type: "map_reduce",
      combineLLM: llm,
      combinePrompt: combinePrompt,
      combineMapPrompt: prompt,
      max_tokens: 1000,
      maxTokens: 1000,
    });
    if (docs.length > 50) {
      docs = docs.slice(0, 50);
    }
    const res1 = await chain.invoke({
      input_documents: docs,
      language: req.body.language,
      max_tokens: 1000,
    });
    console.log({ res1 });
    // 保存到数据库
    if (file) {
      var stats = fs.statSync(filePath);
      const fileData = {
        userId: id,
        name: fileName + "_" + id,
        hash: hash,
        path: dir,
        size: stats.size,
        type: fileName.split(".").pop(),
        ldate: new Date(),
        summary: res1.text,
        roomIds: [req.body.room_id],
      };
      await DB.insertFile(fileData);
      return;
    }
    let fileAdd = {
      userId: id,
      roomIds: [req.body.room_id],
      hash: md5Name,
      name: md5Name + "_" + id,
      path: dir,
      type: req.body.type ?? "url",
      summary: res1.text,
      url: url,
    };
    await DB.insertUrl(fileAdd);
  } catch (err) {
    console.log(err);
    res.write(`服务器维护中(500)。。。\n\n\r\r`);
    res.end();
    return;
  }
});

router.post("/user-tokens", async (req, res) => {
  try {
    if (!req.headers.authorization) {
      res.status(401).json({
        statusCode: 401,
        msg: "缺少token",
        data: null,
      });
      return;
    }
    const user = await DB.checkUserById(req.headers.authorization);
    if (user) {
      res.status(200).json({
        statusCode: 200,
        msg: null,
        data: {
          usedTokens: user.tokensOfUse,
          tokens: user.tokens,
        },
      });
    } else {
      res.status(401).json({
        statusCode: 401,
        msg: "用户不存在",
        data: null,
      });
    }
  } catch (err) {
    console.log(err);
    res.status(400).json({
      statusCode: 400,
      msg: err.message,
      data: null,
    });
  }
});

const serializeChatHistory = (chatHistory) =>
  chatHistory
    .map((chatMessage) => {
      if (chatMessage._getType() === "human") {
        return `Human: ${chatMessage.content}`;
      } else if (chatMessage._getType() === "ai") {
        return `Assistant: ${chatMessage.content}`;
      } else {
        return `${chatMessage.content}`;
      }
    })
    .join("\n");

const performQuestionAnswering = async (
  input,
  llm,
  res,
  user,
  model,
  language,
  chatHistoryMemory
) => {
  let newQuestion = input.question;
  // Serialize context and chat history into strings
  const serializedDocs = formatDocumentsAsString(input.context);
  // console.log({ serializedDocs })
  const chatHistoryString = input.chatHistory
    ? serializeChatHistory(input.chatHistory)
    : null;

  const chain = new LLMChain({
    llm,
    prompt: questionGeneratorTemplate,
  });
  const chain2 = new LLMChain({
    llm,
    prompt: questionPrompt,
  });

  if (chatHistoryString) {
    // Call the faster chain to generate a new question
    const { text } = await chain.invoke({
      chatHistory: chatHistoryString,
      context: serializedDocs,
      question: input.question,
      language,
    }, [
      {
        async handleLLMEnd(output, runId, parentRunId, tag) {
          await updateToken(
            user,
            output.llmOutput.estimatedTokenUsage.totalTokens,
            model
          );
        },
      }
    ]);

    newQuestion = text;
  }

  // console.log({ newQuestion });

  const response = await chain2.invoke(
    {
      chatHistory: chatHistoryString ?? "",
      context: serializedDocs,
      question: newQuestion,
      language,
    },
    {
      callbacks: chainCallbacks(res, user, model),
    }
  );

  // Save the chat history to memory
  await chatHistoryMemory.saveContext(
    {
      input: input.question,
    },
    {
      output: response.text,
    }
  );
  return response.text;
};

/**
 * 链式回调函数
 * @param {Object} res - 响应对象
 * @param {Object} user - 用户对象
 * @param {string} model - 模型名称
 * @returns {Array} - 包含回调函数的数组
 */
const chainCallbacks = (res, user, model) => [
  {
    /**
     * 处理LLM新令牌
     * @param {string} token - 新令牌
     */
    handleLLMNewToken(token) {
      // console.log("token: ", token);
      res.write(token);
    },
    /**
     * 处理LLM结束
     * @param {Object} output - LLM输出对象
     * @param {string} runId - 运行ID
     * @param {string} parentRunId - 父运行ID
     * @param {string} tag - 标签
     */
    async handleLLMEnd(output, runId, parentRunId, tag) {
      console.log(output.llmOutput);
      await updateToken(
        user,
        output.llmOutput.estimatedTokenUsage.totalTokens,
        model
      );
      var endstring = `\n\n\r\r`;
      res.write(endstring);
      res.end();
    },
  },
];

/**
 * 更新令牌数量
 * @param {Object} user - 用户对象
 * @param {number} tokenCount - 令牌数量
 * @param {string} model - 模型名称
 * @returns {Promise<void>}
 */
async function updateToken(user, tokenCount, model) {
  switch (model) {
    case "dalle3":
      tokenCount = (tokenCount + DALLE3_TOKEN_COUNT) * DALLE3_PRICE_PER_TOKEN;
      break;
    case "vision":
      tokenCount = (tokenCount + VISION_TOKEN_COUNT) * VISION_PRICE_PER_TOKEN;
      break;
    case "gpt4":
      tokenCount = tokenCount * GPT4_PRICE_PER_TOKEN;
      break;
    default:
      break;
  }

  await DB.updateToken(user.teamId, user._id, tokenCount);
}

/**
 * 删除聊天历史，先进先出策略
 * @param {Object} llm - LLM对象
 * @param {Object} chatHistoryMemory - 聊天历史对象
 * @param {number} maxTokenLimit - 最大令牌数量
 * @returns {Promise<void>}
 */
async function prunesChatHistory(llm, chatHistoryMemory, maxTokenLimit) {
  const currentMessages = await chatHistoryMemory.chatHistory.getMessages();
  let tokenInfo = await llm.getNumTokensFromMessages(currentMessages);
  // console.log({ tokenInfo });
  if (tokenInfo.totalCount > maxTokenLimit) {
    while (tokenInfo.totalCount > maxTokenLimit) {
      const retainedMessage = currentMessages.shift();
      if (!retainedMessage) {
        console.warn(
          `Could not prune enough messages from chat history to stay under ${maxTokenLimit} tokens.`
        );
        break;
      }
      tokenInfo = await llm.getNumTokensFromMessages(currentMessages);
    }
    await chatHistoryMemory.chatHistory.clear();
    for (const message of currentMessages) {
      await chatHistoryMemory.chatHistory.addMessage(message);
    }
  }
}

/**
 * 下载图片
 * @param {string} url - 图片地址
 * @returns {Promise} - 图片名称
 */
async function download(url) {
  const response = await axios({
    method: "GET",
    url: url,
    responseType: "stream",
  });
  const createDirIfNotExist = (dirPath) => {
    if (!fs.existsSync(dirPath)) {
      fs.mkdirSync(dirPath);
    }
  };
  let dir = path.join(__dirname, "../public/dalle3");
  createDirIfNotExist(dir);
  let fileName = Utils.md5Url(url) + ".png";
  const filePath = path.join(dir, fileName);
  const writer = fs.createWriteStream(filePath);
  await new Promise((resolve, reject) => {
    response.data.pipe(writer);
    writer.on("finish", resolve);
    writer.on("error", reject);
  });

  // 压缩图片
  let compressPath = path.join(dir, "compress");
  createDirIfNotExist(compressPath);
  let compressFilePath = path.join(compressPath, fileName);
  await Utils.compressImg(filePath, compressFilePath);
  
  return Promise.resolve(fileName);
}

module.exports = router;
