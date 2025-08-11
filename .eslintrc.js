/*
 * @Description: eslint配置文件
 * @Author: ymx
 * @Date: 2023-12-21 15:02:01
 * @LastEditors: ymx
 * @LastEditTime: 2024-01-24 10:40:12
 */
module.exports = {
    "env": {
        "node": true,
        "commonjs": true,
        "es2021": true,
        "browser": true,
        "webextensions": true,
    },
    "extends": "eslint:recommended",
    "overrides": [
        {
            "env": {
                "node": true
            },
            "files": [
                ".eslintrc.{js,cjs}"
            ],
            "parserOptions": {
                "sourceType": "script"
            }
        }
    ],
    "parserOptions": {
        "ecmaVersion": "latest"
    },
    "rules": {
    }
}
