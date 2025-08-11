const mongoose = require("mongoose");
var fs = require("fs");
var async = require("async");
var moment = require("moment");
var _ = require("lodash");
const { log } = require("console");
require("dotenv").config({ path: `.env.local` });
mongoose.set('strictQuery', false);
const mongodbUrl = process.env.MONGODB_URL || "mongodb://localhost:27017/wordfurry";
mongoose.connect(
  mongodbUrl,
  { useNewUrlParser: true, useUnifiedTopology: true }
);
const Schema = mongoose.Schema;
const ObjectId = Schema.ObjectId;
const Notes = new Schema({
  userId: ObjectId,
  teamId: ObjectId,
  title: { type: String, required: true }, //标题
  content: { type: String, default: "" },
  prompt: { type: String, required: true },
  tokens: { type: Number, default: 0 },
  isdelete: { type: Boolean, default: false },
  images: { type: Array, default: [] },
  tags: { type: Array, default: [] },
  cdate: { type: Date, default: Date.now },
  ldate: { type: Date, default: Date.now },
});
const Users = new Schema({
  teamId: ObjectId,
  inviteId: ObjectId,
  email: { type: String, required: true },
  password: { type: String, required: true },
  fullname: { type: String, required: true },
  tokens: { type: Number, default: 10000 },
  tokensOfUse: { type: Number, default: 0 },
  systemPrompt: { type: String, default: "" },
  carryContext: { type: Boolean, default: true },
  isdelete: { type: Boolean, default: false },
  cdate: { type: Date, default: Date.now },
  ldate: { type: Date, default: Date.now },
});

const Orders = new Schema({
  userId: ObjectId,
  purchaseID: { type: String, required: true },
  productID: { type: String, required: true },
  status: { type: String, required: true },
  verification: { type: String, default: "" },
  transactionDate: { type: Date, default: Date.now },
});

const AliOrders = new Schema({
  userId: ObjectId,
  outTradeNo: { type: String, required: true },
  status: { type: String, required: true },
  transactionDate: { type: Date, default: Date.now },
});

const StripeOrders = new Schema({
  userId: ObjectId,
  product:{ type: String },
  amount:{type: Number, default: 0},
  outTradeNo: { type: String, required: true },
  status: { type: String, required: true },
  transactionDate: { type: Date, default: Date.now },
});

const Files = new Schema({
  userId: ObjectId,
  roomIds: { type: Array },// 文件在哪个聊天室使用
  hash: { type: String },
  name: { type: String, unique: true },
  path: { type: String, required: true },
  size: { type: Number },
  url: { type: String },
  type: { type: String, required: true },
  token: { type: Number, default: 0 },
  summary: { type: String },
  isdelete: { type: Boolean, default: false },
  cdate: { type: Date, default: Date.now },
  ldate: { type: Date, default: Date.now },
});
const Prompts = new Schema({
  userId: ObjectId,
  prompt: { type: String, required: true },
  cdate: { type: Date, default: Date.now },
});
const formSchema = new mongoose.Schema({
  field: { type: String, default: "", required: true},
  default: { type: String, default: "", required: true },
  hint: { type: String, default: "" }
});
const AdminPrompts = new Schema({
  case: { type: String, required: true },
  icon: { type: String, required: true },
  color: { type: String },
  today: { type: String },
  role: { type: String },
  image: { type: String },
  model: { type: String, required: true },
  prompt: { type: String, required: true },
  form: [formSchema],
  work: { type: String, required: true },
  workIcon: { type: String, required: true },
  lang: { type: String, required: true },
  delete: { type: Boolean, default: false},
  indexWork: { type: Number, default: 0},
  indexCase: { type: Number, default: 0},
  cdate: { type: Date, default: Date.now },
  ldate: { type: Date, default: Date.now },
});



var Collection = {
  users: mongoose.model("Users", Users),
  notes: mongoose.model("Notes", Notes),
  orders: mongoose.model("Orders", Orders),
  aliorders: mongoose.model("AliOrders", AliOrders),
  stripeorders: mongoose.model("StripeOrders", StripeOrders),
  files: mongoose.model("Files", Files),
  prompts: mongoose.model("Prompts", Prompts),
  adminPrompts: mongoose.model("AdminPrompts", AdminPrompts),
};

var DBMongo = {
  users: Collection.users,
  notes: Collection.notes,
  orders: Collection.orders,
  aliorders: Collection.aliorders,
  files: Collection.files,
  prompts: Collection.prompts,
  adminPrompts: Collection.adminPrompts,
  stripeorders: Collection.stripeorders,

  signup: function (params, callback) {
    var that = this;
    if (params.email != "") {
      that.users
        .where({ email: params.email.toLowerCase() })
        .count(function (err, num) {
          if (num == 0) {
            that.users.create(
              {
                email: params.email.toLowerCase(),
                password: params.password,
                cdate: moment(),
                fullname: params.fullname,
                ldate: moment(),
              },
              function (err, doc) {
                if (err) {
                  console.log(err);
                } else {
                  callback(err, doc);
                }
              }
            );
          } else {
            err = "repeat account";
            doc = {};
            callback(err, doc);
          }
        });
    } else {
      err = "robot account";
      doc = {};
      callback(err, doc);
    }
  },

  signApple: async function (params, callback) {
    var that = this;
    if (params.email != "") {
      var user = await that.users.findOne({
        email: params.email.toLowerCase(),
      });
      if (user == null || user.length > 0) {
        user = await that.users.create({
          email: params.email.toLowerCase(),
          password: params.password,
          fullname: params.fullname,
          cdate: moment(),
          ldate: moment(),
        });
        err = "";
        callback(err, user);
      } else {
        err = "repeat account";
        callback(err, user);
      }
    } else {
      err = "robot account";
      doc = {};
      callback(err, doc);
    }
  },
  //登陆
  signin: async function (params, callback) {
    if (params.email && params.email != "") {
      this.users.findOneAndUpdate(
        {
          email: params.email.toLowerCase(),
          password: params.password,
          $or: [{ isdelete: false }, { isdelete: null }],
        },
        { ldate: moment(), isdelete: false },
        { password: 0 },
        function (err, doc) {
          if (err) {
            console.log(err);
          }
          if (doc) {
            callback(err, doc);
          } else {
            err = "wrong password";
            doc = {};
            callback(err, doc);
          }
        }
      );
    } else {
      err = "wrong password";
      doc = {};
      callback(err, doc);
    }
  },
  checkUserById: async function (userId) {
    const res = await this.users.findOne(
      { _id: mongoose.Types.ObjectId(userId) },
      { password: 0 }
    );
    return res;
  },
  checkUserByEmail: async function (email) {
    const res = await this.users.findOne({ email: email }, { password: 0 });
    return res;
  },
  changePassword: async function (userId, password) {
    const res = await this.users.updateOne(
      { _id: userId },
      { password: password }
    );
    return res;
  },
  newPrompt: async function (userId, prompt) {
    const res = await this.prompts.create({
      userId: userId,
      prompt: prompt,
    });
    return res;
  },
  removePrompt: async function (userId, proId) {
    const res = await this.prompts.deleteOne({
      _id: proId,
      userId: userId,
    });
    return res;
  },
  getPrompts: async function (userId) {
    const res = await this.prompts.find({ userId: userId });
    return res;
  },
  createNote: async function (
    userId,
    teamId,
    title,
    content,
    prompt,
    images,
    tokens
  ) {
    const res = await this.notes.create({
      userId: userId,
      teamId: teamId,
      title: title,
      content: content,
      prompt: prompt,
      images: images,
      tokens: tokens,
    });
    return res;
  },
  saveNote: async function (noteId, content, title) {
    const res = await this.notes.updateOne(
      { _id: noteId },
      { content: content, title: title, ldate: moment() }
    );
    return res;
  },
  updateNote: async function (
    noteId,
    userId,
    teamId,
    title,
    content,
    selected,
    tokens
  ) {
    const findres = await this.notes.findOne({ _id: noteId, userId: userId });
    if (findres != null) {
      var con = content;
      if (findres.content != "") {
        con = findres.content + "\n" + content;
      }
      if (selected != "" && selected != null) {
        con = findres.content.replace(selected, selected + "\n" + content);
      }

      const res = await this.notes.updateOne(
        { _id: findres._id },
        { title: title, teamId: teamId, content: con, $inc: { tokens: tokens } }
      );
      //扣费逻辑
      if (teamId != null && teamId != 0) {
        await this.users.updateOne(
          { _id: mongoose.Types.ObjectId(teamId) },
          { $inc: { tokensOfUse: tokens } }
        );
      } else {
        await this.users.updateOne(
          { _id: mongoose.Types.ObjectId(userId) },
          { $inc: { tokensOfUse: tokens } }
        );
      }
      return res;
    } else {
      return null;
    }
  },
  updateToken: async function (teamId, userId, tokens) {
    if (teamId != null && teamId != 0) {
      await this.users.updateOne(
        { _id: mongoose.Types.ObjectId(teamId) },
        { $inc: { tokensOfUse: tokens } }
      );
    } else {
      await this.users.updateOne(
        { _id: mongoose.Types.ObjectId(userId) },
        { $inc: { tokensOfUse: tokens } }
      );
    }
  },
  updateTokens: async function (teamId, userId, tokens) {
    if (teamId != null && teamId != 0) {
      await this.users.updateOne(
        { _id: mongoose.Types.ObjectId(teamId) },
        { $inc: { tokens: tokens } }
      );
    } else {
      await this.users.updateOne(
        { _id: mongoose.Types.ObjectId(userId) },
        { $inc: { tokens: tokens } }
      );
    }
  },
  deleteUser: async function (userId) {
    const res = await this.users.updateOne(
      { _id: mongoose.Types.ObjectId(userId) },
      { isdelete: true }
    );
    return res;
  },
  deleteTeam: async function (userId) {
    const res = await this.users.updateOne(
      { _id: mongoose.Types.ObjectId(userId) },
      { teamId: null }
    );
    return res;
  },
  deleteNote: async function (noteId) {
    const res = await this.notes.updateOne(
      { _id: mongoose.Types.ObjectId(noteId) },
      { isdelete: true }
    );
    return res;
  },
  getNotes: async function (userId, page) {
    const user = await this.checkUserById(userId);
    var teamId = [userId];
    const limit = 25; // 每页显示的记录数
    const skip = (page - 1) * limit; // 跳过的记录数，根据页码计算

    if (user.teamId != 0 && user.teamId != null) {
      const teams = await this.users.find(
        { teamId: user.teamId, $or: [{ isdelete: false }, { isdelete: null }] },
        { _id: 1 }
      );
      teams.map(function (v, index) {
        teamId[index] = mongoose.Types.ObjectId(v._id);
      });
    }
    const res = await this.notes
      .aggregate([
        {
          $match: {
            userId: userId,
            $or: [
              { teamId: { $in: teamId } },
              { isdelete: false },
              { isdelete: null },
            ],
          },
        },
        {
          $lookup: {
            from: "users",
            localField: "userId",
            foreignField: "_id",
            as: "user",
          },
        },
      ])
      .sort({ cdate: -1 })
      .skip(skip)
      .limit(limit)
      .exec();
    return res;
  },
  getTeam: async function (teamId) {
    const teams = await this.users
      .find(
        { teamId: teamId, $or: [{ isdelete: false }, { isdelete: null }] },
        { password: 0 }
      )
      .sort({ cdate: -1 });
    return teams;
  },
  inviteTeam: async function (userId, teamId) {
    if (teamId != 0 && teamId != null) {
      const res = await this.users.updateOne(
        { _id: userId },
        { teamId: teamId }
      );
      return res;
    }
    return null;
  },
  updateUserInviteId: async function (userId, inviteId) {
    const res = await this.users.updateOne(
      { _id: userId },
      { inviteId: inviteId }
    );
    return res;
  },
  inviteTeamByEmail: async function (email, teamId) {
    if (teamId != 0 && teamId != null) {
      const res = await this.users.updateOne(
        { email: email.toLowerCase() },
        { teamId: teamId }
      );
      return res;
    }
    return null;
  },
  updateUserSystemPrompt: async function (userId, systemPrompt) {
    const res = await this.users.updateOne(
      { _id: userId },
      { systemPrompt: systemPrompt },
      { new: true }
    );
    return res;
  },
  updateUserCarryContext: async function (userId, carryContext) {
    const res = await this.users.findOneAndUpdate(
      { _id: userId },
      { carryContext: carryContext },
      { new: true }
    );
    return res;
  },
  updateUserFullName: async function (userId, fullname) {
    const res = await this.users.findOneAndUpdate(
      { _id: userId },
      { fullname: fullname }
    );
    return res;
  },
  makeOrder: async function (userId, tokens, param) {
    const que = await this.orders.count({
      purchaseID: param.purchaseID,
      productID: param.productID,
    });
    if (que == 0) {
      const res = await this.orders.create({
        userId: userId,
        purchaseID: param.purchaseID,
        productID: param.productID,
        status: param.status,
        verification: param.verificationData,
        transactionDate: param.transactionDate,
      });
      await this.users.updateOne(
        { _id: mongoose.Types.ObjectId(userId) },
        { $inc: { tokens: tokens } }
      );
      return res;
    } else {
      return null;
    }
  },
  makeStripeOrder: async function (userId, param) {
    const que = await this.stripeorders.count({
      userId: param.userId,
      outTradeNo: param.outTradeNo,
    });
    if (que == 0) {
      const res = await this.stripeorders.create({
        userId: userId,
        outTradeNo: param.outTradeNo,
        status: param.status,
        transactionDate: new Date(),
      });
      console.log(res)
      return res;
    } else {
      return null;
    }
  },
  updateStripeOrder: async function (userId, outTradeNo,tokens) {
    const que = await this.stripeorders.findOne({ userId:userId,outTradeNo:outTradeNo });
    console.log("updateStripeOrder que", que);
    if (que) {
      if (que.status != "sucess") {
        const res = await this.users.updateOne(
          { _id: mongoose.Types.ObjectId(que.userId) },
          { $inc: { tokens: tokens } }
        );
        const orderres = await this.stripeorders.updateOne(
          { outTradeNo: que.outTradeNo },
          { $set: { status: "sucess" } }
        );
        console.log("stripeorders update", res, orderres);
        return res;
      }
    }
  },
  makeAliOrder: async function (userId, tokens, outTradeNo, status) {
    const que = await this.aliorders.find({ outTradeNo });
    console.log("makeAliOrder que", que);
    if (que == null || que.length == 0) {
      const res = await this.aliorders.create({
        userId: userId,
        outTradeNo: outTradeNo,
        status: status,
      });
      console.log("makeAliOrder res", res);
      return res;
    } else {
      if (que[0].status != "sucess") {
        const res = await this.users.updateOne(
          { _id: mongoose.Types.ObjectId(que[0].userId) },
          { $inc: { tokens: tokens } }
        );
        const orderres = await this.aliorders.updateOne(
          { outTradeNo: que[0].outTradeNo },
          { $set: { status: "sucess" } }
        );
        console.log("makeAliOrder update", res, orderres);
        return res;
      }
      return null;
    }
  },
  insertFile: async function (params) {
    try {
      await this.files.init();
      const res = await this.files.create(params);
      return res;
    } catch (e) {
      console.log("create error: ", e);
      const res = await this.files
        .findOneAndUpdate(
          { userId: params.userId, name: params.name },
          { $set: { ldate: new Date(), isdelete: false } },
          { new: true }
        )
        .lean();
      return res;
    }
  },
  getFiles: async function (userId, page) {
    const limit = 25; // 每页显示的记录数
    const skip = (page - 1) * limit; // 跳过的记录数，根据页码计算
    const res = await this.files
      .find({ userId: userId, isdelete: false })
      .skip(skip)
      .limit(limit)
      .sort({ ldate: -1 })
      .lean();
    // Get name, path, size, type, and ldate properties
    return res.map((file) =>
      _.pick(file, ["name", "url", "path", "size", "type", "ldate"])
    );
  },
  deleteFile: async function (userId, fileName) {
    const res = await this.files
      .findOneAndUpdate(
        { userId: userId, name: new RegExp(".*" + fileName + "$") },
        { $set: { isdelete: true } },
        { new: true }
      )
      .lean();
    return res;
  },
  getFileWithHash: async function (hash) {
    const res = await this.files.findOne({ hash: hash }).lean();
    return res;
  },
  getFileWithName: async function (userId, fileName) {
    const res = await this.files
      .findOne({ userId: userId, name: fileName })
      .lean();
    return res;
  },
  renewFile: async function (userId, fileName, file, roomId,) {
    const res = await this.files
      .findOneAndUpdate(
        { userId: userId, name: fileName },
        {
          ldate: new Date(),
          isdelete: false,
          size: file.size,
          type: file.type,
          token: file.token,
          path: file.path,
          url: file.url,
          hash: file.hash,
          $addToSet: { roomIds: roomId },
        },
        { new: true, upsert: true }
      )
      .lean();
    return res;
  },
  insertUrl: async function ({ userId, name, url, path, token, roomIds, summary }) {
    const res = await this.files
      .findOneAndUpdate(
        { userId, url },
        { userId, name, url, path, token, type: "url", ldate: new Date(), roomIds, summary },
        { upsert: true, new: true }
      )
      .lean();
    return res;
  },
  findUrl: async function (userId, url) {
    const res = await this.files.findOne({ userId, url }).lean();
    return res;
  },
  renewUrl: async function (userId, url, roomId) {
    const res = await this.files
      .findOneAndUpdate(
        { userId: userId, url: url},
        { ldate: new Date(), isdelete: false, $addToSet: { roomIds: roomId }},
        { new: true }
      )
      .lean();
    return res;
  },
  findFileByPath: async function (userId, path) {
    const res = await this.files.findOne({ userId, path }).lean();
    return res;
  },
  findFileByRoomId: async function (roomId) {
    const res = await this.files.find({ roomIds: { $in: [roomId] } }).lean();
    return res;
  },
  deleteFileById: async function (id) {
    const res = await this.files.deleteOne({ _id: id }).lean();
    return res;
  },
  // 获取所有的systemPrompt systemPrompt 根据work分类
  // 结果是这种样式
  // {
  //   "works": [
  //     {
  //         "work": "Logo创意大全",
  //         "model": "dalle",
  //         "icon": "f094",
  //         "cases": [
  //             {
  //                 "case": "球队Logo",
  getAdminPrompts: async function (lang) {
    const res = await this.adminPrompts.find({ lang: lang, delete: false }).sort({indexWork:1,indexCase:1,ldate:1}).lean();

    const works = _.uniqBy(res, "work");

    const result = works.map((work) => {
      const cases = res.filter((item) => item.work === work.work);
      return {
        work: work.work,
        model: work.model,
        icon: work.workIcon,
        cases: cases.map((item) => {
          var caseItem = {
            case: item.case,
            prompt: item.prompt,
            model: item.model,
            form: Array.from(item.form).map((item) => {
              var picked = _.pickBy(item, function (value, key) {
                if (value != null && value != "") {
                  return value;
                }
              });
              return picked;

            }),
            icon: item.icon,
            color: item.color,
            image: item.image,
            today: item.today,
            role: item.role,
          };
          return _.pickBy(caseItem, function (value, key) {
            if (value != null && value != "") {
              return value;
            }
          });
        }),
      };
    });

    return result;
  },
  insertAdminPrompt: async function (params) {
    const res = await this.adminPrompts.create(params);
    return res;
  },
  getAdminPromptsLimit: async function (lang, search, start, count, sort) {
    var query = { lang: lang };
    if (search != null && search != '') {
      query.case = { $regex: search };
    }
    if(sort == null){
      sort = { indexWork:1,indexCase:1,ldate: 1};
    }
    if(start == null){
      start = 0;
    }
    if(count == null){
      count = null;
    }
    const res = await this.adminPrompts.find(query)
      .skip(start).limit(count).sort(sort).lean();
    return res;
  },
  getAdminPromptsCount: async function (lang, search) {
    var query = { lang: lang };
    if (search != null && search != '') {
      query.case = { $regex: search };
    }
    const res = await this.adminPrompts.countDocuments(query).lean();
    return res;
  },
  updateAdminPrompt: async function (id,params) {
    params.ldate = new Date();
    if(id == null){
      id = mongoose.Types.ObjectId();
    }
    const res = await this.adminPrompts.findOneAndUpdate(
      { _id: id },
      params,
      { new: true ,upsert:true}
    ).lean();
    return res;
  },
  deleteAdminPrompt: async function (params) {
    const res = await this.adminPrompts.deleteOne(
      { _id: params._id },
    ).lean();
    return res;
  },
};
module.exports = DBMongo;
