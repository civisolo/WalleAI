/**
 * 1. POST /process_file :上传文件,保存文件到upload文件夹，通过服务处理文件，返回处理只有的embedding路径。
 * 2. POST /chat : 通过服务获取聊天结果
 * 3. POST /get_files : 获取用户的文件列表
 */
/* eslint-disable no-unused-vars */
/* eslint-disable no-undef */

require('dotenv').config({ path: `.env.local` });

var express = require("express");
var router = express.Router();
var DB = require("../db.js");
const rateLimit = require("express-rate-limit");
const axios = require("axios");
var utility = require("utility");
const path = require("path");
const fs = require("fs");
const _ = require("lodash");
const crypto = require("crypto");
const { validateHeaderName } = require("http");

// const token = process.env.INTERNAL_TOKEN; // 如需内部校验可启用

/* GET users listing. */
router.get("/", function (req, res, next) {});
const limiter = rateLimit({
  windowMs: 1 * 60 * 1000, // 3 minutes
  max: 600, // limit each IP to 100 requests per windowMs
});

//  apply to all requests
router.use(limiter);

const repeatLimiter = rateLimit({
  windowMs: 5 * 1000, // 1 hour window
  max: 1, // start blocking after 5 requests
  message:
    "Too many accounts requests from this IP, please try again after 10 seconds",
});

router.post("/process_file", async (req, res) => {
  console.log("process_file");
  const id = req.headers.authorization;
  if (!id) {
    res.status(401).send("Unauthorized");
    return;
  }
  const user = await DB.checkUserById(req.headers.authorization);
  if (!user || !user.email) {
    res.status(401).send("Unauthorized");
    return;
  }
  var fileDir;
  try {
    const imgdata = req.body.file;
    const filename = req.body.fileName;
    var url = req.body.url;

    var type = "";
    var nameMd5 = "";
    if (url) {
      type = "url";

      // 处理URL字符
      url = url.trim();
      if (!/^https?:\/\//i.test(url)) {
        url = "https://" + url;
      }

      var pattern =
        /(https?:\/\/)?([\da-z\.-]+)\.([a-z]{2,6})(:\d{1,5})?([\/\w\.-]*)*\/?(#[\S]+)?/;
      var isValid = pattern.test(url);
      if (!isValid) {
        console.log("url is invalid: ", url);
        res.status(400).send("inValid URL");
        return;
      }

      nameMd5 = utility.md5(url);
    } else if (filename) {
      type = "file";
      nameMd5 = utility.md5(filename);
    }

    const parentDir = path.resolve(__dirname, "..");
    fileDir = path.join(parentDir, "uploads", id + "", nameMd5 + "");

    if (!fs.existsSync(path.join(parentDir, "uploads"))) {
      fs.mkdirSync(path.join(parentDir, "uploads"));
    }
    if (!fs.existsSync(path.join(parentDir, "uploads", id + ""))) {
      fs.mkdirSync(path.join(parentDir, "uploads", id + ""));
    }
    if (!fs.existsSync(path.join(fileDir))) {
      fs.mkdirSync(path.join(fileDir));
    }
    // embedding 文件目录
    const embedingsPath = path.join(fileDir, "embedings");
    if (!fs.existsSync(embedingsPath)) {
      fs.mkdirSync(embedingsPath);
    }
    const outFilePath = path.join(embedingsPath, "index.json");

    var result;
    if (type == "file") {
      result = await createFile(
        fileDir,
        nameMd5,
        filename,
        imgdata,
        outFilePath,
        res,
        id
      );
      if (!result) return;
    } else if (type == "url") {
      var urlInDb = await DB.findUrl(id, url);
      if (urlInDb) {
        console.log(urlInDb);
        var doc = await DB.renewUrl(id, url);
        if (urlInDb.name.indexOf(id) != -1) {
          urlInDb.name = urlInDb.name.split("_" + id)[0];
        }
        res.json({
          success: true,
          tokenUsage: urlInDb.token,
          file: _.pick(urlInDb, ["name", "url", "path", "type", "ldate"]),
        });
        return;
      }
      var urlData = {
        userId: id,
        path: outFilePath,
        name: url + "_" + id,
        url: url,
        type: "url",
        ldate: new Date(),
      };
      console.log(urlData);
      result = await handleUrl(url, outFilePath, id, urlData);
    }

    // 更新token
    await DB.updateToken(
      user.teamId,
      user._id,
      Math.round(result.tokenUsage / 5)
    );
    // 处理完成，可以开始对话，返回embedings文件路径, 每次chat携带这个文件路径
    res.json({ success: true, ...result });
  } catch (e) {
    // console.log(e)
    console.log(e.message);
    // 删除文件
    if (fs.existsSync(fileDir)) {
      fs.rmdirSync(fileDir, { recursive: true });
    }
    res.status(400).json({ error: e.message });
  }
});

async function createFile(
  fileDir,
  nameMd5,
  filename,
  imgdata,
  outFilePath,
  res,
  id
) {
  // 原始文件目录
  const originalPath = path.join(fileDir, "original");
  if (!fs.existsSync(originalPath)) {
    fs.mkdirSync(originalPath);
  }

  // 保存file到filepath
  const filePath = path.join(
    fileDir,
    "original",
    nameMd5 + "." + filename.split(".").pop()
  );
  console.log(filePath);
  // to convert base64 format into random filename
  const base64Data = imgdata.replace(/^data:([A-Za-z-+/]+);base64,/, "");
  fs.writeFileSync(filePath, base64Data, { encoding: "base64" });

  // 获取文件hash
  var fileBuffer = fs.readFileSync(filePath);
  const hash = crypto.createHash("sha256").update(fileBuffer).digest("hex");

  var fileInDb = await DB.getFileWithHash(hash);
  console.log("fileInDb:", fileInDb);
  if (fileInDb) {
    await DB.renewFile(id, filename + "_" + id, fileInDb);
    fileInDb.name = filename;
    fileInDb.ldate = new Date();
    res.json({
      success: true,
      tokenUsage: fileInDb.token ?? 1000,
      file: _.pick(fileInDb, ["name", "path", "size", "type", "ldate"]),
    });
    return false;
  }

  var stats = fs.statSync(filePath);
  const fileData = {
    userId: id,
    name: filename + "_" + id,
    hash: hash,
    path: outFilePath,
    size: stats.size,
    type: filename.split(".").pop(),
    ldate: new Date(),
  };
  // 使用 llms 处理 file
  const result = await handleFile(originalPath, outFilePath, id, fileData);

  return result;
}

async function handleFile(filePath, outFilePath, id, fileData) {
  const resu = await axios.post(
    "http://127.0.0.1:9997/embed_file",
    { filePath, outFilePath },
    {
      headers: {
        "Content-Type": "application/json",
        Authorization: "Bearer " + token,
      },
    }
  );
  if(fileData){
    fileData.token = resu.data.token_usage;
    console.log("file:", fileData);

    var doc = await DB.insertFile(fileData);
    if (!doc) {
      doc = fileData;
    }
    if (doc.name.indexOf(id) != -1) {
      doc.name = doc.name.split("_" + id)[0];
    }
    const data = resu.data;
    return {
      tokenUsage: data.token_usage,
      file: _.pick(doc, ["name", "path", "size", "type", "ldate"]),
    };
  }else{
    return {tokenUsage: resu.data.token_usage}
  }
}

async function handleUrl(url, outFilePath, id, urlData) {
  const resu = await axios.post(
    "http://127.0.0.1:9997/embed_url",
    { url, outFilePath },
    {
      headers: {
        "Content-Type": "application/json",
        Authorization: "Bearer " + token,
      },
    }
  );
  if(urlData){
    const data = resu.data;
    urlData.token = data.token_usage;
  
    const result = await DB.insertUrl(urlData);
    if (result.name.indexOf(id) != -1) {
      result.name = result.name.split("_" + id)[0];
    }
    return {
      tokenUsage: data.token_usage,
      file: _.pick(result, ["name", "url", "path", "type", "ldate"]),
    };
  }else{
    return {tokenUsage: resu.data.token_usage}
  }
}

router.post("/chat", async (req, res) => {
  try {
    const id = req.headers.authorization;
    if (!id) {
      res.status(401).send("Unauthorized");
      return;
    }
    const user = await DB.checkUserById(req.headers.authorization);
    if (!user || !user.email) {
      res.status(401).send("Unauthorized");
      return;
    }
    res.setHeader("Cache-Control", "no-cache, no-transform");
    res.setHeader("Access-Control-Allow-Origin", "*");
    res.setHeader("Connection", "keep-alive");
    res.setHeader("X-Accel-Buffering", "no");
    res.flushHeaders();

    var question = req.body.question;
    const filePath = req.body.filePath;
    const language = req.body.language;
    const first = req.body.first;
    const fileType = req.body.fileType;
    // 判断filePath的文件创建时间距今有没有超过7天，超过则重新embedding
    var tokenOfReStore = 0;
    if (first) {
      question =
        "根据文档的具体内容，请总结和摘要这个10个可以提问的问题。问题的输出格式为：文档的每个部分的内容，并按顺序输出摘要，字数至少300字, " +
        "并总结5-/n你可以向我提问，例如：/n1./n...";

      if (fileType) {
        if (fileType == "url") {
          question =
            "请一步一步阅读并总结摘要一下这个网站的每个部分的内容，并按顺序输出摘要，内容不少于300字," +
            "并总结5-10个可以提问的问题。问题的输出格式为：/n你可以向我提问，例如：/n1./n...";
          tokenOfReStore = await reStoreFileEmbedding(filePath, id);
        }
      }
    }

    if (language) {
      question = "并使用" + language + "输出： " + question;
    }

    const message = { question, filePath };
    const chatStream1 = chatStream(message);
    for await (const chunk of chatStream1) {
      // 格式： data: {"sources": [{"start": 1373199, "end": 1374365}], "choices": [{"text": "."}]}
      // data: [DONE]
      var str = chunk.toString();
      const messages = str.split("data: ").filter((str) => str.trim() !== "");
      for (const message of messages) {
        // console.log("message", message)
        if (message.startsWith("[DONE]")) {
          // res.write('event: done\n');
          // res.write('data: \n\n');
          // console.log("tokenOfReStore:", tokenOfReStore)
          // console.log("chat use: ", message.split("[DONE]")[1])
          var tokenUse = parseInt(message.split("[DONE]")[1]) + tokenOfReStore;
          console.log("tokenUse:", tokenUse);
          await DB.updateToken(user.teamId, user._id, tokenUse);
          res.write(`\n\n本次对话消耗 ${tokenUse} 个token`);
          break;
        }
        if (message === "[ERROR]") {
          res.write("error");
          break;
        }
        const data = JSON.parse(message);

        res.write(data.choices[0].text);
      }
    }
    res.end();
  } catch (e) {
    console.log(e.message);
    res.write("error");
    res.end();
  }
});

async function reStoreFileEmbedding(filePath, id) {
  // 1. 获取文件的修改时间
  var stat = await fs.statSync(filePath);
  var mtime = stat.mtime;
  var now = new Date();
  var diff = now.getTime() - mtime.getTime();
  var days = Math.floor(diff / (24 * 3600 * 1000));
  if (days > 7) {
    var doc = await DB.findFileByPath(id, filePath);
    if(doc !=null){
      var result = await handleUrl(doc.url, filePath, id, null)
      console.log("result", result);
      return result.tokenUsage;
    }else{
      return 0;
    }
  }
  return 0;
}

async function* chatStream(data) {
  const token =
    "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjYwMjQ2ZjQwZjQwZjQwMDA0MjQ2ZjQwZiIsImlhdCI6MTYxN";
  const res = await axios.post("http://127.0.0.1:9997/chat", data, {
    headers: {
      "Content-Type": "application/json",
      Authorization: "Bearer " + token,
    },
    responseType: "stream",
  });
  const stream = res.data;
  for await (const chunk of stream) {
    yield chunk;
  }
}

router.post("/get_files", async (req, res) => {
  try {
    const id = req.headers.authorization;
    if (!id) {
      res.status(401).send("Unauthorized");
      return;
    }
    const user = await DB.checkUserById(req.headers.authorization);
    if (!user || !user.email) {
      res.status(401).send("Unauthorized");
      return;
    }
    var page = 1;
    if (req.body.page != null) {
      page = req.body.page;
    }
    const files = await DB.getFiles(id, page);
    files.map((file) => {
      file.name = file.name.split("_" + id)[0];
      if (file.name.startsWith("https://") || file.name.startsWith("http://")) {
        file.name = file.name.replace(RegExp('https?://', "g"), '');
      }
      return file;
    });
    // console.log('files', files)
    res.json({ success: true, files });
  } catch (e) {
    console.log(e.message);
    res.status(400).json({ error: e.message });
  }
});

router.post("/delete_file", async (req, res) => {
  try {
    const id = req.headers.authorization;
    if (!id) {
      res.status(401).send("Unauthorized");
      return;
    }
    const user = await DB.checkUserById(req.headers.authorization);
    if (!user || !user.email) {
      res.status(401).send("Unauthorized");
      return;
    }

    var fileName = req.body.fileName;
    fileName = req.body.fileName + "_" + id;
    await DB.deleteFile(id, fileName);

    res.json({ success: true });
  } catch (e) {
    console.log(e.message);
    res.status(400).json({ error: e.message });
  }
});

module.exports = router;
