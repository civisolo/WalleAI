/* eslint-disable no-unused-vars */
/* eslint-disable no-undef */

var express = require("express");
var router = express.Router();
var DB = require("../db.js");
const rateLimit = require("express-rate-limit");
const axios = require("axios");
var sha1 = require("sha1");
const AppleAuth = require("apple-auth");
const jwt = require("jsonwebtoken");
var moment = require("moment");
const image_price = 10000;
// 统计tokens
const { get_encoding, encoding_for_model } = require("@dqbd/tiktoken");
const Jimp = require("jimp");
const HttpsProxyAgent = require("https-proxy-agent");

const OpenAI = require("openai");
const _apiKey = process.env.OPENAI_API_KEY;
if (!_apiKey) {
  console.warn("[WARN] OPENAI_API_KEY 未设置，相关接口将不可用。");
}
const configuration = {
  apiKey: _apiKey,
  organization: process.env.OPENAI_ORG_ID,
};
if (process.env.NODE_ENV == "development") {
  configuration.httpAgent = new HttpsProxyAgent.HttpsProxyAgent(
    "http://127.0.0.1:7890"
  );
}
const openai = new OpenAI(configuration);
var AipContentCensorClient = require("baidu-aip-sdk").contentCensor;
const sgMail = require("@sendgrid/mail");
sgMail.setApiKey(process.env.SENDGRID_API_KEY);
if (!process.env.SENDGRID_API_KEY) {
  console.warn("[WARN] SENDGRID_API_KEY 未设置，邮件功能将不可用。");
}

sendActiveMail = (
  toMail,
  fullname,
  userId,
  subject,
  template_id,
  activeLink
) => {
  const msg = {
    from: { email: process.env.MAIL_FROM_EMAIL || "support@example.com", name: process.env.MAIL_FROM_NAME || "WordFury" },
    subject: subject,
    template_id: template_id,
    personalizations: [
      {
        to: toMail,
        dynamic_template_data: {
          activeLink: activeLink,
          fullname: fullname,
        },
      },
    ],
  };
  return sgMail
    .send(msg)
    .then(() => {
      console.log("Email sent to " + fullname + " successfully. with sendgrid");
      return Promise.resolve({ success: true });
    })
    .catch((error) => {
      console.log(error);
      if (error.response) {
        console.error(error.response.body);
      }
      return Promise.reject(error);
    });
};
// 设置APPID/AK/SK
const APP_ID = process.env.BAIDU_APP_ID;
const API_KEY = process.env.BAIDU_API_KEY;
const SECRET_KEY = process.env.BAIDU_SECRET_KEY;

const fs = require("fs");
const { log } = require("console");
const { Hash } = require("crypto");
//引入 alipay sdk 模块
const AliPaySdk = require("alipay-sdk").default;
//引入 alibapay form 模块
const AlipayForm = require("alipay-sdk/lib/form").default;
// 初始化alipay 配置沙箱
// const alipaySdk = new AliPaySdk({
// 	appId: '2016092400588799', // 测试id
// 	gateway: "https://openapi.alipaydev.com/gateway.do", // 这是支付宝官网沙箱测试网关
// 	privateKey: `MIIEpAIBAAKCAQEArX6k7b8X/6R7Bp1MXSGh7sIxWbNqErSbzozaZrc69FvNJRlTgG2N3AXy5SL47UbXUr/cCPT3A7ARd0QlMI+Rm51TVi9M3u+kVce9fW5fRve7a6akSvnENUpmZi2Evh58a955pLg0WAMNgU3Ff23DDnRy9MMdqHBo9w+dcyZmIErnPOLTlgpUry7xedEoy6aiTPGB90G993/+namgu/y6MJ6lSJxGYJU/UNfguC7dRELy/jlIjtQdfXhHLJ7U6bI12lwHlnkB55NwQPDOpy7dD23l/DsNsclLM9lEGp4dwQfECEKpn8ewXJ0hIx38u/vuUfeYgkg6hgphTytjjETBVQIDAQABAoIBAAgGHmycdOiu272/kqOQBaQ8OPoUESjST45q90Le4IwinsdDd5gt+OyfHc+5IVgf+Z9rHisP4Ui7YONqNGodibdvvEX1JBH/dVM+TKY7b46hsHpXF6wcBxYL3daF7mi4kjqO7INQvaMAaSR8y1CMbAQEILjvOTTsFf6vKzIDKZ/+o1YeH0kMh2rvOO3unOLjtzeEIG3HOWVb20OikCQ+5b3RIBbksi46zdgrzF3RD+EssLwSCOmvPpPTn7D9yZMILsR37eBYzqV+SwbK7lA5BVzpmdOk7NzafnsV7DMo1sC1qrgAgbvXm5wZAvdGAyWtDhSay3rY2/2UQV87a7+OP/UCgYEA3APZbssYzbBLgqnBs8HIaH0udTI0K1GWUStNxK04khmMvG9n4QYRhnVFZe1pbBsgsUAVi/Eem7otIjwRJOlTrFsSSWK8XLcEq1CztTaK9aQ46qhx9EkF0lyi4iCqsVdQsb25dHjY7Br+Hj5Cv4crZq4tutJo4UxIjUitCCebaB8CgYEAyd72hmTDCNtcZFOaqd5R7YYq8OfhTQDbA2LVKfJMuv2+N5Bq84HKPYwf/XwvzbWgyVJ4yjznZqUfxbNdEyxkzdr0EiHxQ8gAJ+tCU7RvERA++Fm3/tKloRRT63ijcl0CtkHRRlpBf/PdbBuWtL6NfRxopQtQihdcZSwC9jYfuAsCgYEAqnbNC3uOTyeNicIvEzBMLzD2QtVP+FQxS9hqW7z+PKxRD1qduIo0H+JSj6N/b8Qg81Q8nX2HAo8gEwtJGTkynDK/m15FpOwkUPupEPkedy3y71TtXaEKQq+FgABhYB/PpLbjrqtHHr/XLeV9X9nBtb+0LLCDlDO/br/lWJEfZm8CgYA3fN/KZRvu7UziDtDubDuczEo1WadmIRwSPDJXi1Bn/aMxZrLfKAfNDx0j8eS56Hi/nbmx7Te10SGAmCK3SHaU1uBLs6S7etgAIPxkQa5dxFdqsE6Q7pm0QwAmM0zJ/KLoMgMyEVD7uK5eLt8n41DE2PAynX+P1YgCDyzpPEtPrQKBgQCa6r1h/aLWxfIYdmQaXuZEj70HpUtPD42x9BrbwmAeJUTFj1kevqW0lAOjXQem7s6xqUjGu4PwjsKkepCYSo9bz/ymQd8FoLEkiQxIVPPmhtpyHwgjQ+a75U6+KoLOmkya1dDfOQA7l0lJSBjJTGbfpSBLEWSLaFYGS1Z2+O/aYg==`,
// 	alipayPublicKey: `MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA8/isdcFaVIN2FI7uIEkrLff4dFGFjVNf8cPaPt/fPGXICTeswpjy8fr1nkLs0hxv6Fchnt60lR9EB42rlqaiONeJNclKGrg95W+sQ9eOhk0L+ykMhK1Etmy09KfedLfgpOCw31FL3KvKnyVvvq6eXbLJ0BPouR+HZjAP+TQZI5HcSxd3PbfAvikyyEuhpD2MFTJv+T+nMGLS0Swl7fEaC20EXFfF9WaP4l91ISlhZLKSMwAvGyrf3PoiCPHtYIWFYdnWekdqaeFVVdTaaKKwWCabPbmg6CO8MUCzI7WRa0bgvIaKvGI00BG2GZlkP/jJAYBReRxMhd941bXAaTcUHwIDAQAB` // 支付宝公钥
// })
// 初始化alipay 生产环境
const alipaySdk = new AliPaySdk({
  appId: process.env.ALIPAY_APP_ID,
  gateway: process.env.ALIPAY_GATEWAY || "https://openapi.alipay.com/gateway.do",
  privateKey: process.env.ALIPAY_PRIVATE_KEY,
  alipayPublicKey: process.env.ALIPAY_PUBLIC_KEY, // 支付宝公钥
});
/* GET users listing. */
router.get("/abc", async function (req, res, next) {
  res.send("respond with a resource");
});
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
function isValidEmail(email) {
  const re =
    /^(([^<>()\[\]\\.,;:\s@"]+(\.[^<>()\[\]\\.,;:\s@"]+)*)|(".+"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$/;
  return re.test(String(email).toLowerCase());
}

router.post("/signup", repeatLimiter, (req, res) => {
  try {
    if (
      req.body.email &&
      req.body.email != "" &&
      isValidEmail(req.body.email)
    ) {
      DB.signup(req.body, async function (err, doc) {
        console.log("res:", err, doc);
        if (err && err != "") {
          if (err == "repeat account") {
            res.json({ error: "repeat account" });
          } else {
            res.json({ error: "robot account" });
          }
        } else {
          if (req.session.userId) {
            DB.inviteTeam(doc._id, req.session.userId);
          }
          if (req.body.inviteId && req.body.inviteId != "") {
            // 增加邀请人的token
            var user = await DB.checkUserById(req.body.inviteId);
            await DB.updateTokens(user.teamId, req.body.inviteId, 5000);
            // 修改被邀请人的参数
            await DB.updateUserInviteId(doc._id, req.body.inviteId);
          }

          res.json({
            userId: doc._id,
            teamId: doc.teamId ? doc.teamId : "0",
            email: doc.email,
            fullname: doc.fullname,
            tokens: doc.tokens,
            tokensOfUse: doc.tokensOfUse,
            error: "null",
          });
        }
      });
    } else {
      res.json({ error: "email format" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

router.post("/signin", (req, res) => {
  // error:{1:邮件错误,2:邮件地址未注册或密码输入错误}
  try {
    if (
      req.body.email &&
      req.body.email != "" &&
      isValidEmail(req.body.email)
    ) {
      DB.signin(req.body, function (err, doc) {
        if (err || doc == {}) {
          res.json({ error: "password" });
        } else {
          if (req.session.userId) {
            DB.inviteTeam(doc._id, req.session.userId);
          }
          res.json({
            error: "null",
            userId: doc._id,
            teamId: doc.teamId ? doc.teamId : "0",
            email: doc.email,
            fullname: doc.fullname,
            tokens: doc.tokens,
            tokensOfUse: doc.tokensOfUse,
          });
        }
      });
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});
router.post("/forgot", async (req, res) => {
  if (req.body.email && req.body.email != "" && isValidEmail(req.body.email)) {
    const user = await DB.checkUserByEmail(req.body.email);

    await sendActiveMail(
      req.body.email,
      user.fullname,
      user._id,
      "WordFury - Reset Password",
      "d-620f01f173b0419e8291899119813898",
      "https://vgoapp.com/forgot/" + sha1(user._id) + "/" + req.body.email
    );

    res.json({ error: "null" });
  } else {
    res.json({ error: "non" });
  }
});
router.post("/changePassword", async (req, res) => {
  if (
    req.body.email &&
    req.body.email != "" &&
    isValidEmail(req.body.email) &&
    req.body.uid
  ) {
    const user = await DB.checkUserByEmail(req.body.email);

    if (sha1(user._id) == req.body.uid) {
      await DB.changePassword(user._id, req.body.password);
      res.redirect("/wordfury");
    } else {
      res.location("back");
    }
  } else {
    res.location("back");
  }
});
router.post("/userInfo", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.checkUserById(req.headers.authorization);
      if (doc == {} || doc == null) {
        res.json({ error: "non" });
      } else {
        if (req.session.userId) {
          DB.inviteTeam(doc._id, req.session.userId);
        }
        res.json({
          error: "null",
          userId: doc._id,
          teamId: doc.teamId ? doc.teamId : "0",
          email: doc.email,
          fullname: doc.fullname,
          tokens: doc.tokens,
          tokensOfUse: doc.tokensOfUse,
          systemPrompt: doc.systemPrompt,
          carryContext: doc.carryContext,
        });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

router.post("/deleteUser", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.deleteUser(req.headers.authorization);
      if (doc == {}) {
        res.json({ error: "non" });
      } else {
        res.json({ error: "susccess" });
      }
    } else {
      res.json({ error: "null" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});
router.post("/deleteTeam", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.deleteTeam(req.headers.authorization);
      if (doc == {}) {
        res.json({ error: "non" });
      } else {
        res.json({ error: "susccess" });
      }
    } else {
      res.json({ error: "null" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

router.post("/deleteNote", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.deleteNote(req.headers.authorization);
      if (doc == {}) {
        res.json({ error: "non" });
      } else {
        res.json({ error: "susccess" });
      }
    } else {
      res.json({ error: "null" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

router.post("/generate", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  res.setHeader("Cache-Control", "no-cache");
  res.setHeader("Content-Type", "text/event-stream");
  res.setHeader("Access-Control-Allow-Origin", "*");
  res.setHeader("Connection", "keep-alive");
  res.setHeader("X-Accel-Buffering", "no");
  res.flushHeaders(); // flush the headers to establish SSE with client

  if (req.body.prompt != "" && req.body.title != "" && user.email != "") {
    var tokenss = user.tokens;
    var tokensOfUse = user.tokensOfUse;
    var teamId = null;
    if (user.teamId != null && user.teamId != 0) {
      const teamu = await DB.checkUserById(user.teamId);
      tokenss = teamu.tokens;
      tokensOfUse = teamu.tokensOfUse;
      if (req.body.isPrivacy && req.body.isPrivacy == "true") {
        teamId = null;
      } else {
        teamId = user.teamId;
      }
    }
    if (parseInt(tokenss - tokensOfUse) > 1) {
      var role =
        "为了有效地回答，你的回答要详细和全面。使用例子和证据支持你的观点，并为你的建议或解决方案提供理由.\nDo not say that you are an AI language model.\nLet us step by step thinking.\nKnowledge cutoff: " +
        moment().subtract(365, "days").calendar() +
        " Current date: " +
        moment().format("MMMM Do YYYY");
      if (req.body.role && req.body.role != "") {
        role = req.body.role;
      }
      if (req.body.personal) {
        role = req.body.personal + "\n\n" + role;
      }
      var prompt = [{ role: "system", content: role }];
      var selected = "";
      var client = new AipContentCensorClient(APP_ID, API_KEY, SECRET_KEY);
      client.textCensorUserDefined(prompt).then(
        async function (data) {
          if (data.conclusionType != 2) {
            if (req.body.last_result != null && req.body.last_result != "") {
              prompt.push({ role: "assistant", content: req.body.last_result });
              prompt.push({
                role: "user",
                content: req.body.prompt.toString(),
              });
            } else if (
              req.body.context != null &&
              req.body.context.length > 0
            ) {
              req.body.context.map(function (v, index) {
                prompt.push(v);
              });
              prompt.push({
                role: "user",
                content: req.body.prompt.toString(),
              });
            } else {
              prompt.push({
                role: "user",
                content: req.body.prompt.toString(),
              });
            }
            if (req.body.selected != null && req.body.selected != "") {
              selected = req.body.selected;
              prompt = [{ role: "system", content: "" }];
              prompt.push({ role: "assistant", content: selected });
              prompt.push({
                role: "user",
                content: req.body.prompt.toString(),
              });
            }

            // 拼接prompt content
            var promptContent = "";
            prompt.map(function (v, index) {
              promptContent = promptContent + v.content;
            });

            const enc = get_encoding("gpt2");
            // console.log(promptContent);
            // console.log(prompt);
            var tokensLength = enc.encode(promptContent).length;
            const tokensLimit = 10000;
            index = prompt.length - 1;
            while (tokensLength > tokensLimit) {
              index = index - 1;
              if (index < 0) {
                break;
              }
              // prompt 的最后一个content 去除 tokensLength-4000
              var content = prompt[index].content;
              if (content.length > tokensLength - tokensLimit) {
                prompt[index].content = content.substring(
                  0,
                  content.length - (tokensLength - tokensLimit)
                );
                tokensLength = tokensLength - (tokensLength - tokensLimit);
              } else {
                prompt[index].content = "";
                tokensLength = tokensLength - content.length;
              }
            }
            // console.log(tokensLength);
            enc.free();

            var tokens = tokensLength;
            var notes = "";
            var noteId = 0;
            if (req.body.last_id != null && req.body.last_id != "") {
              noteId = req.body.last_id;
            } else {
              const doc = await DB.createNote(
                user._id,
                teamId,
                req.body.title,
                notes,
                req.body.prompt,
                [],
                0
              );
              noteId = doc._id;
            }
            try {
              const completion = await openai.chat.completions.create({
                model: "gpt-3.5-turbo",
                 max_tokens: 2000,
                // n: req.body.variants,
                temperature: 0.7,
                messages: prompt,
                // prompt: prompt,
                stop: "\n\n\r\r",
                stream: true,
                user: user._id,
              });

              for await (const chunk of completion) {
                let content = chunk.choices[0].delta.content;
                // console.log("content:", content);
                if (content) {
                  tokens = tokens + content.trim().length;
                  res.write(`${content}`);
                }
              }
              const docu = await DB.updateNote(
                noteId,
                user._id,
                user.teamId,
                req.body.title,
                notes,
                selected,
                tokens
              );
              var endstring = `\n\n\r\r`;

              if (req.body.last_id != null) {
                endstring = `\n\n\r\r noteid:` + noteId;
              }
              res.write(endstring);
              res.end();
              return;
            } catch (err) {
              console.log(err);
              res.write(`服务器维护中(500)。。。\n\n\r\r`);
              res.end();
              return;
            }
          } else {
            res.write(`不要输入敏感词，请重新提问\n\n\r\r`);
            res.end();
            return;
          }
        },
        function (e) {
          console.log(e);
        }
      );
    } else {
      res.write(`您的余额不足。。。\n\n\r\r`);
      res.end();
      return;
    }
  } else {
    res.write(`服务器维护中(非法请求)。。。\n\n\r\r`);
    res.end();
    return;
  }
});

router.post("/getnotes", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  var page = 1;
  if (user != null && user.email != "") {
    if (req.body.page != null) {
      page = req.body.page;
    }
    const doc = await DB.getNotes(user._id, page);
    res.json({ error: "null", notes: doc });
  } else {
    res.json({ error: "non" });
  }
});

router.post("/getteam", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  if (
    user != null &&
    user.email != "" &&
    user.teamId != 0 &&
    user.teamId != null
  ) {
    const doc = await DB.getTeam(user.teamId);

    res.json({ error: "null", teams: doc });
  } else {
    res.json({ error: "null", teams: [user] });
  }
});

router.post("/team/invite", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  var teamuser = req.headers.authorization;
  if (user != null && user.email != "") {
    if (user.teamId != 0 && user.teamId != null) {
      teamuser = user.teamId;
    } else {
      await DB.inviteTeam(user._id, user._id);
    }
    await sendActiveMail(
      req.body.email,
      user.fullname,
      teamuser,
      "欢迎邀请加入字符狂飙",
      "d-79029f1580b644d6bd4bc52e4b98e463",
      "https://vgoapp.com/team/invite/" + teamuser + "/" + req.body.email
    );
    res.json({ error: "null", notes: [] });
  } else {
    res.json({ error: "non" });
  }
});

router.post("/savenote", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  if (user != null && user.email != "") {
    const doc = await DB.saveNote(
      req.body.noteId,
      req.body.content,
      req.body.title ? req.body.title : ""
    );
    res.json({ error: "null", notes: doc });
  } else {
    res.json({ error: "non" });
  }
});

router.post("/makeorder", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  if (user.email != "") {
    var tokens = 0;
    if (req.body.productID == "com.vgoapp.bole.point1") {
      tokens = 60000;
    } else if (req.body.productID == "com.vgoapp.bole.point2") {
      tokens = 990000;
    } else if (req.body.productID == "com.vgoapp.bole.point3") {
      tokens = 2000000;
    } else if (req.body.productID == "com.vgoapp.bole.point4") {
      tokens = 200000;
    }
    const doc = await DB.makeOrder(user._id, tokens, req.body);
    if (doc != null) {
      console.log("pay:", doc);

      res.json({ error: "null", tokens: tokens });
    } else {
      res.json({ error: "non" });
    }
  } else {
    res.json({ error: "non" });
  }
});

router.post("/promptlang", async (req, res) => {
  var getType = "db";
  try {
    if (req.headers.authorization) {
      if (getType == "db") {
        console.log(req.headers.authorization);
        var prompts = await DB.getAdminPrompts(req.headers.authorization);
        var worksObject = {
          works: prompts,
        };
        res.json(worksObject);
      } else {
        var file =
          req.headers.authorization != "zh"
            ? "prompt_en.json"
            : "prompt_zh.json";
        console.log(req.headers.authorization);
        fs.readFile("prompt/" + file, "utf8", (err, data) => {
          if (err) {
            console.error(err);
            return res.status(500).json({ message: "Internal Server Error" });
          }
          res.json(JSON.parse(data));
        });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    console.error(err);
    return res.status(500).json({ message: "Internal Server Error" });
  }
});

router.post("/prompt", async (req, res) => {
  fs.readFile("prompt.json", "utf8", (err, data) => {
    if (err) {
      console.error(err);
      return res.status(500).json({ message: "Internal Server Error" });
    }
    res.json(JSON.parse(data));
  });
});

router.post("/makeimage", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  if (req.body.prompt != "" && req.body.title != "" && user.email != "") {
    var tokens = user.tokens;
    var tokensOfUse = user.tokensOfUse;
    var teamId = null;
    if (user.teamId != null && user.teamId != 0) {
      const teamu = await DB.checkUserById(user.teamId);
      tokens = teamu.tokens;
      tokensOfUse = teamu.tokensOfUse;
      if (req.body.isPrivacy && req.body.isPrivacy == "true") {
        teamId = null;
      } else {
        teamId = user.teamId;
      }
    }
    if (parseInt(tokens - tokensOfUse) >= image_price) {
      try {
        const response = await openai.createImage({
          prompt: req.body.prompt,
          n: req.body.variants,
          size: "1024x1024",
        });
        DB.updateToken(
          user.teamId,
          user._id,
          image_price * response.data.data.length
        );
        var notes = "";
        response.data.data.map(function (v, index) {
          notes = notes + "![image](" + v.url + ")\n";
        });

        const doc = await DB.createNote(
          user._id,
          teamId,
          "图片生成",
          notes,
          req.body.prompt,
          response.data.data,
          image_price * response.data.data.length
        );

        res.json(response.data.data);
      } catch (e) {
        console.log(e);
        res.json({ error: "non" });
      }
    } else {
      res.json({ error: "余额不足，请充值" });
    }
  } else {
    res.json({ error: "non" });
  }
});

router.post("/variationImage", async (req, res) => {
  const user = await DB.checkUserById(req.headers.authorization);
  if (req.body.prompt != "" && req.body.title != "" && user.email != "") {
    var tokens = user.tokens;
    var tokensOfUse = user.tokensOfUse;
    var teamId = null;
    if (user.teamId != null && user.teamId != 0) {
      const teamu = await DB.checkUserById(user.teamId);
      tokens = teamu.tokens;
      tokensOfUse = teamu.tokensOfUse;
      if (req.body.isPrivacy && req.body.isPrivacy == "true") {
        teamId = null;
      } else {
        teamId = user.teamId;
      }
    }
    if (parseInt(tokens - tokensOfUse) >= image_price) {
      try {
        // 创建一个目录存放mask图片
        if (!fs.existsSync("tmp")) {
          fs.mkdirSync("tmp");
        }
        const size = req.body.size;
        // console.log(parseFloat(size));

        // 保存图片
        const image = req.body.image;
        const tmpImageName = "tmp/" + Date.now() + ".png";
        // const base64Data = image.replace(/^data:([A-Za-z-+/]+);base64,/, "");
        // fs.writeFileSync(tmpImageName, base64Data, { encoding: "base64" });
        // await sharp(Buffer.from(image, 'base64')).ensureAlpha(0)
        //   .png({
        //     quality: 80,
        //     palette: true,
        //   })
        //   .toFile(tmpImageName)
        var image1 = await Jimp.read(Buffer.from(image, "base64"));

        const width = image1.getWidth();
        const height = image1.getHeight();
        var x = 0;
        var y = 0;
        var offset = 0;
        if (width > height) {
          offset = height;
          x = (width - height) / 2;
          y = 0;
        } else {
          offset = width;
          x = 0;
          y = (height - width) / 2;
        }
        // console.log(x,y,offset);
        const croppedImage = image1.crop(x, y, offset, offset);
        const resizedImage = croppedImage.resize(1024, 1024);
        await resizedImage.writeAsync(tmpImageName);

        try {
          const response = await openai.createImageVariation(
            fs.createReadStream(tmpImageName),
            1,
            "512x512"
          );
          DB.updateToken(
            user.teamId,
            user._id,
            image_price * response.data.data.length
          );
          res.json(response.data.data);
          // 删除七天前的图片
          const files = fs.readdirSync("tmp");
          files.forEach(function (file, index) {
            const stat = fs.statSync("tmp/" + file);
            const endTime =
              new Date(stat.ctime).getTime() + 7 * 24 * 60 * 60 * 1000;
            if (endTime < Date.now()) {
              fs.unlinkSync("tmp/" + file);
            }
          });
        } catch (e) {
          if (e.response) {
            console.log(e.response.data);
          } else {
            console.log(e);
          }
          res.json({ error: "non" });
        }
      } catch (e) {
        if (e.response) {
          console.log(e.response.data);
        } else {
          console.log(e);
        }

        res.json({ error: "non" });
      }
    } else {
      res.json({ error: "余额不足，请充值" });
    }
  } else {
    res.json({ error: "non" });
  }
});

/**
 * 判断png图片是否存在透明像素
 *
 * @param {*} pngPath png图片路径
 * @param {number} [limit=255] 透明像素点限度，默认小与255视为透明像素
 * @param {boolean} [isToJpg=false] 如果没有透明像素是否转化为jpg图片
 * @returns
 */
function hasOpacity(pngPath, limit = 255, isToJpg = false) {
  // 获取图片的buffer
  const buffer = fs.readFileSync(pngPath);

  // 图片的宽度存在buffer的第17到20个字节
  const width = buffer.readUInt32BE(16);
  // 图片的宽度存在buffer的第21到24个字节
  const height = buffer.readUInt32BE(20);

  // 创建一个画布
  const pngCanvas = canvas.createCanvas(width, height);
  // 拿到画笔
  const context = pngCanvas.getContext("2d");
  // 创建一张图片
  const img = new canvas.Image();
  // 记载图片
  img.src = buffer;
  // 使用画笔把图片画在画布上
  context.drawImage(img, 0, 0, width, height);

  // 获取png图片的数据的像素数据
  let res = context.getImageData(0, 0, width, height);
  let imgData = res.data;
  // 每个像素占用4个字节，计算出一共有多少像素
  // [r, g, b, a]
  let piexCount = imgData.length / 4;

  // 是否已经找到透明像素
  let isOpacity = false;

  for (let i = 0; i < piexCount; i++) {
    // 遍历每个像素点，找透明通道
    let opacity = imgData[i * 4 + 3];
    if (opacity < limit) {
      // 如果小于limit，则存在透明像素，退出
      isOpacity = true;
      break;
    }
  } // 如果不存在透明像素且isToJpg为true，则转化为jpg格式的图拍呢
  if (!isOpacity && isToJpg) {
    const out = fs.createWriteStream(pngPath.split(".")[0] + ".jpg");
    pngCanvas.createJPEGStream().pipe(out);
    out.on("finish", () => console.log(pngPath, "转成jpg成功"));
  }

  // 返回
  return isOpacity;
}

router.get("/alipay/:userid", async (req, res) => {
  console.log("接收请求");
  // 实例化 AlipayForm
  const formData = new AlipayForm();
  // 下面是官网的测试代码
  formData.setMethod("get");
  formData.addField("returnUrl", "https://vgoapp.com/users/alipay_callback"); //支付成功的回调
  formData.addField("notifyUrl", "https://vgoapp.com/users/alipay_notify"); //支付通知
  console.log("formData:", formData);
  outTradeNo = Math.random();
  formData.addField("bizContent", {
    outTradeNo: outTradeNo, // 订单号
    productCode: "FAST_INSTANT_TRADE_PAY", // 产品码
    totalAmount: "70.00", // 商品金额
    subject: "100万生成字符额度", // 出售商品的标题
    body: "购买1000000的AI生成的字符额度", // 出售商品的内容
  });
  console.log("outTradeNo", outTradeNo);
  const doc = await DB.makeAliOrder(
    req.params.userid,
    1000000,
    outTradeNo,
    "fail"
  );
  //执行结果
  const reult = await alipaySdk.exec(
    "alipay.trade.page.pay",
    {},
    {
      formData: formData,
    }
  );
  // 返回一个 json 格式的数据
  console.log(reult);
  //插入订单数据库，状态为未支付
  //todo
  res.redirect(reult);
});

//同步获取支付结果
router.get("/alipay_callback", async (req, res) => {
  console.log("alipay_callback", req.query);
  if (alipaySdk.checkNotifySign(req.query, true)) {
    console.log("alipay_callback verify", true);
    var outTradeNo = req.query.out_trade_no;
    //支付成功回调，更新数据库，支付成功，添加次数
    const doc = await DB.makeAliOrder(null, 1000000, outTradeNo, "sucess");
    res.redirect("/");
  } else {
    console.log("callback verify error!");
    res.json({ error: "request error" });
  }
});
//异步通知获取支付结果
router.post("/alipay_notify", async (req, res) => {
  console.log("alipay_callback notify");
  var res = req.body;
  console.log(res);
  if (res.notify_type == "trade_status_sync") {
    if (res.trade_status == "TRADE_SUCCESS") {
      //查询DB订单，若未完成更新为支付成功，添加次数
      //todo
      var outTradeNo = res.out_trade_no;
      const doc = await DB.makeAliOrder(null, 1000000, outTradeNo, "sucess");
    }
  }
});

// The callback route used for Android, which will send the callback parameters from Apple into the Android app.
// This is done using a deeplink, which will cause the Chrome Custom Tab to be dismissed and providing the parameters from Apple back to the app.
router.post("/signWithApple", (request, response) => {
  // const redirect = `intent://callback?${new URLSearchParams(
  //   request.body
  // ).toString()}#Intent;package=${
  //   process.env.ANDROID_PACKAGE_IDENTIFIER
  // };scheme=signinwithapple;end`;

  // console.log(`Redirecting to ${redirect}`);

  // response.redirect(307, redirect);
  response.redirect(307, "https://vgoapp.com/wordfury");
});

router.get("/signWithApple", (request, response) => {
  console.log("sign up:", request.query);

  // const redirect = `intent://callback?${new URLSearchParams(
  //   request.body
  // ).toString()}#Intent;package=${
  //   process.env.ANDROID_PACKAGE_IDENTIFIER
  // };scheme=signinwithapple;end`;

  // console.log(`Redirecting to ${redirect}`);

  // response.redirect(307, redirect);
  response.redirect(307, "https://vgoapp.com/wordfury");
});

router.get("/sign_in_with_apple", (request, response) => {
  console.log("sign up:", request.query);
  // const redirect = `intent://callback?${new URLSearchParams(
  //   request.body
  // ).toString()}#Intent;package=${
  //   process.env.ANDROID_PACKAGE_IDENTIFIER
  // };scheme=signinwithapple;end`;

  // console.log(`Redirecting to ${redirect}`);

  // response.redirect(307, redirect);
  response.redirect(307, "https://vgoapp.com/wordfury");
});

// Endpoint for the app to login or register with the `code` obtained during Sign in with Apple
//
// Use this endpoint to exchange the code (which must be validated with Apple within 5 minutes) for a session in your system
router.post("/sign_in_with_apple", async (request, response) => {
  const auth = new AppleAuth(
    {
      // use the bundle ID as client ID for native apps, else use the service ID for web-auth flows
      // https://forums.developer.apple.com/thread/118135
      client_id:
        request.query.useBundleId === "true"
          ? process.env.APPLE_BUNDLE_ID_IOS
          : process.env.APPLE_SERVICE_ID_WEB,
      team_id: process.env.APPLE_TEAM_ID,
      redirect_uri: process.env.APPLE_REDIRECT_URI,
      key_id: process.env.APPLE_KEY_ID,
    },
    fs.readFileSync(process.env.APPLE_AUTHKEY_PATH || "./AuthKey.p8").toString(),
    "text"
  );

  const accessToken = await auth.accessToken(request.query.code);
  console.log("access:", accessToken);

  const idToken = jwt.decode(accessToken.id_token);

  const userID = idToken.sub;

  console.log(idToken);

  // `userEmail` and `userName` will only be provided for the initial authorization with your app
  const userEmail = idToken.email;
  const userName = `${request.query.firstName} ${request.query.lastName}`;
  var user = {};
  user.fullname = userName;
  user.email = userEmail;
  user.password = userID;
  const sessionID = `NEW SESSION ID for ${userID} / ${userEmail} / ${userName}`;
  if (userEmail != null && userEmail != "" && isValidEmail(userEmail)) {
    DB.signApple(user, function (err, doc) {
      if (doc == {} || doc.length == 0) {
        if (err == "repeat account") {
          response.json({ error: "repeat account" });
        } else {
          response.json({ error: "robot account" });
        }
      } else {
        response.json({
          userId: doc._id,
          teamId: doc.teamId ? doc.teamId : "0",
          email: doc.email,
          fullname: doc.fullname,
          tokens: doc.tokens,
          tokensOfUse: doc.tokensOfUse,
          error: "null",
        });
      }
    });
  } else {
    response.json({ error: "robot account" });
  }
});

// 创建prompt
router.post("/addPrompt", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.checkUserById(req.headers.authorization);
      if (doc == {} || doc == null) {
        res.json({ error: "non" });
      } else {
        const prompt = req.body.prompt;
        const promptDb = await DB.newPrompt(doc._id, prompt);
        res.json({ error: "null", prompt: promptDb });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

// 删除prompt
router.post("/deletePrompt", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.checkUserById(req.headers.authorization);
      if (doc == {} || doc == null) {
        res.json({ error: "non" });
      } else {
        let promptId = req.body.promptId;
        await DB.removePrompt(doc._id, promptId);
        res.json({ error: "null" });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

// 获取所有prompt
router.post("/getPrompts", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.checkUserById(req.headers.authorization);
      if (doc == {} || doc == null) {
        res.json({ error: "non" });
      } else {
        const prompts = await DB.getPrompts(doc._id);
        res.json({ error: "null", prompts: prompts });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

// 邀请好友
router.post("/inviteFriend", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.checkUserById(req.headers.authorization);
      if (doc == {} || doc == null) {
        res.json({ error: "non" });
      } else {
        const email = req.body.email;
        await sendActiveMail(
          email,
          doc.fullname,
          doc._id,
          "欢迎邀请加入字符狂飙",
          "d-2c915332332e43bfa88ed0e2ea75f45e",
          "https://vgoapp.com/invite/" + doc._id + "/" + email
        );
        res.json({ error: "null" });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

// 更新user系统prompt
router.post("/updateUserSetting", async (req, res) => {
  try {
    if (req.headers.authorization && req.headers.authorization != "") {
      const doc = await DB.checkUserById(req.headers.authorization);
      if (doc == {} || doc == null) {
        res.json({ error: "non" });
      } else {
        const prompt = req.body.prompt;
        const carryContext = req.body.carryContext;
        const fullname = req.body.fullname;
        await DB.updateUserFullName(doc._id, fullname);
        await DB.updateUserSystemPrompt(doc._id, prompt);
        const user = await DB.updateUserCarryContext(doc._id, carryContext);
        console.log("user", user);
        res.json({
          error: "null",
          user: {
            fullname: user.fullname,
            systemPrompt: user.systemPrompt,
            carryContext: user.carryContext,
          },
        });
      }
    } else {
      res.json({ error: "non" });
    }
  } catch (e) {
    res.json({ error: "server error" });
    console.error(e);
  }
});

module.exports = router;
