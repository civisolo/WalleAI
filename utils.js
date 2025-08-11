/*
 * @Description: 工具函数
 * @Author: ymx
 * @Date: 2023-12-21 14:42:37
 * @LastEditors: ymx
 * @LastEditTime: 2023-12-29 14:12:24
 */
const fs = require("fs");
const path = require("path");
var utility = require("utility");
const crypto = require("crypto");
const Jimp = require("jimp");
const sharp = require('sharp');

module.exports = {
  createDir: function (userId, fileMd5) {
    const parentDir = path.resolve(__dirname, ".");
    const secondDirName = "vector_file";
    const fileDir = path.join(parentDir, secondDirName, userId, fileMd5);
    console.log({ fileDir });

    const createDirIfNotExist = (dirPath) => {
      if (!fs.existsSync(dirPath)) {
        fs.mkdirSync(dirPath);
      }
    };

    createDirIfNotExist(path.join(parentDir, secondDirName));
    createDirIfNotExist(path.join(parentDir, secondDirName, userId.toString()));
    createDirIfNotExist(fileDir);
    return fileDir;
  },
  md5Url: function (url) {
    if (!url) {
      throw new Error("url is not valid");
    }
    url = url.trim();
    if (!/^https?:\/\//i.test(url)) {
      url = "https://" + url;
    }

    var pattern =
      /(https?:\/\/)?([\da-z\.-]+)\.([a-z]{2,6})(:\d{1,5})?([\/\w\.-]*)*\/?(#[\S]+)?/;
    console.log(url);
    var isValid = pattern.test(url);
    if (!isValid) {
      throw new Error("url is not valid");
    }
    return utility.md5(url);
  },
  saveFile: function (userId, fileName, nameMd5, file) {
    const fileDir = this.createDir(userId, nameMd5);
    // 原始文件目录
    const originalPath = path.join(fileDir, "original");
    if (!fs.existsSync(originalPath)) {
      fs.mkdirSync(originalPath);
    }

    // 保存file到filepath
    const filePath = path.join(
      fileDir,
      "original",
      nameMd5 + "." + fileName.split(".").pop()
    );
    // to convert base64 format into random filename
    const base64Data = file.replace(/^data:([A-Za-z-+/]+);base64,/, "");
    fs.writeFileSync(filePath, base64Data, { encoding: "base64" });

    // 获取文件hash
    var fileBuffer = fs.readFileSync(filePath);
    const hash = crypto.createHash("sha256").update(fileBuffer).digest("hex");

    return { hash, filePath };
  },
  resizeImage: async function (req, res) {
    let base64 = req.body.image_base64;
    let mime = base64.match(/data:([a-zA-Z0-9]+\/[a-zA-Z0-9-.+]+).*,.*/);
    if (!mime) {
      res.write(`图片格式不正确\n\n\r\r`);
      res.end();
      return;
    }

    let base64Data = base64.replace(/^data:([A-Za-z-+/]+);base64,/, "");
    let dataBuffer = Buffer.from(base64Data, "base64");
    var image1 = await Jimp.read(dataBuffer);
    const width = image1.getWidth();
    const height = image1.getHeight();

    if (width > 512 || height > 512) {
      let scale = width > height ? 512 / width : 512 / height;
      var newWidth;
      var newHeight;
      if (width > height) {
        newWidth = 512;
        newHeight = height * scale;
      } else {
        newWidth = width * scale;
        newHeight = 512;
      }
      image1.resize(newWidth, newHeight);
      base64 = await image1.getBase64Async(mime[1]);
    }
    return base64;
  },
  compressImg: async function (filePath, outputPath) {
    await sharp(filePath)
      .png({ quality: 50 })
      .toFile(outputPath)
  }
};
