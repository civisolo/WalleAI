import 'package:i18n_extension/i18n_extension.dart';


extension Localization on String {
  //

  static final _t = Translations("zh_cn") +
      const {
        "zh_cn": "欢迎使用WALLE",
        "zh_tw": "欢迎使用WALLE",
        "zh_hk": "欢迎使用WALLE",
        "en_us": "Welcome to WALLE",
      }+
      {
        "zh_cn": "WALLE",
        "zh_tw": "WALLE",
        "zh_hk": "WALLE",
        "en_us": "WALLE",
      }+
      {
        "zh_cn": "字数额度：%d个字符",
        "zh_tw": "字數額度：%d個字符",
        "zh_hk": "字數額度：%d個字符",
        "en_us": "Tokens quotas：%d char",
      }+
      {
        "zh_cn": "已用额度：%d个字符",
        "zh_tw": "已用額度：%d個字符",
        "zh_hk": "已用額度：%d個字符",
        "en_us": "Tokens of use：%d char",
      }+
      {
        "zh_cn": "日间模式",
        "zh_tw": "日间模式",
        "zh_hk": "日間模式",
        "en_us": "Light Mode",
      }+
      {
        "zh_cn": "夜间模式",
        "zh_tw": "夜间模式",
        "zh_hk": "夜間模式",
        "en_us": "Dark Mode",
      }+
      {
        "zh_cn": "帐户管理",
        "zh_tw": "帐户管理",
        "zh_hk": "帳戶管理",
        "en_us": "Account",
      }+
      {
        "zh_cn": "团队管理",
        "zh_tw": "团队管理",
        "zh_hk": "團隊管理",
        "en_us": "Teams",
      }+
      {
        "zh_cn": "帮助我们成长",
        "zh_tw": "帮助我们成长",
        "zh_hk": "幫助我們成長",
        "en_us": "Help us grow",
      }+
      {
        "zh_cn": "登出帐户",
        "zh_tw": "登出帐户",
        "zh_hk": "登出帳戶",
        "en_us": "Sign out",
      }+
      {
        "zh_cn": "删除帐户",
        "zh_tw": "删除帐户",
        "zh_hk": "刪除帳戶",
        "en_us": "Delete Account",
      }+
      {
        "zh_cn": "删除",
        "zh_tw": "删除",
        "zh_hk": "刪除",
        "en_us": "Delete",
      }+
      {
        "zh_cn": "确定要删除吗？",
        "zh_tw": "确定要删除吗？",
        "zh_hk": "確定要刪除嗎？",
        "en_us": "Are you sure delete?",
      }+
      {
        "zh_cn": "是否删除帐户?",
        "zh_tw": "是否删除帐户?",
        "zh_hk": "是否刪除帳戶?",
        "en_us": "Are you sure delete your account?",
      }+
      {
        "zh_cn": "取消",
        "zh_tw": "取消",
        "zh_hk": "取消",
        "en_us": "Cancel",
      }+
      {
        "zh_cn": "确定",
        "zh_tw": "确定",
        "zh_hk": "確定",
        "en_us": "Confirm",
      }+
      {
        "zh_cn": "内容输出语言",
        "zh_tw": "内容输出语言",
        "zh_hk": "内容输出语言",
        "en_us": "Output Language",
      } +
      {
        "zh_cn": "立即充值",
        "zh_tw": "立即充值",
        "zh_hk": "立即充值",
        "en_us": "Charge tokens",
      } +
      {
        "zh_cn": "加载产品中...",
        "zh_tw": "載入產品中...",
        "zh_hk": "加載產品中...",
        "en_us": "Products loading...",
      } +
      {
        "zh_cn": "充值字数额度",
        "zh_tw": "充值字數額度",
        "zh_hk": "充值字數額度",
        "en_us": "Charge tokens",
      } +
      {
        "zh_cn": "用户不存在",
        "zh_tw": "用戶不存在",
        "zh_hk": "使用者不存在",
        "en_us": "User does not exist. ",
      } +
      {
        "zh_cn": "密码不正确或帐户不存在",
        "zh_tw": "密碼不正確或帳戶不存在",
        "zh_hk": "密碼不正確或帳戶不存在",
        "en_us": "Incorrect password or account does not exist.",
      } +
      {
        "zh_cn": "密码不正确",
        "zh_tw": "密碼不正確",
        "zh_hk": "密碼不正確",
        "en_us": "Incorrect password",
      } +
      {
        "zh_cn": "用户已存在或服务器错误",
        "zh_tw": "用戶已存在或服務器錯誤",
        "zh_hk": "使用者已存在或伺服器錯誤",
        "en_us": "User already exists or server error.",
      } +
      {
        "zh_cn": "购买使用额度时，APP需用户注册邮箱等信息，否则无法充分提供内容服务。",
        "zh_tw": "购买使用额度时，APP需用户注册邮箱等信息，否则无法充分提供内容服务",
        "zh_hk": "购买使用额度时，APP需用户注册邮箱等信息，否则无法充分提供内容服务",
        "en_us": "When purchasing usage quota, the APP requires users to register email and other information, otherwise it cannot fully provide content services.",
      } +
      {
        "zh_cn": "您的姓名",
        "zh_tw": "您的姓名",
        "zh_hk": "您的姓名",
        "en_us": "Your fullname",
      } +
      {
        "zh_cn": "隐私条款",
        "zh_tw": "隱私條款",
        "zh_hk": "隱私條款",
        "en_us": "Term of Privacy",
      } +
      {
        "zh_cn": "密码",
        "zh_tw": "密碼",
        "zh_hk": "密碼",
        "en_us": "Password",
      } +
      {
        "zh_cn": "请重复输入密码",
        "zh_tw": "請重複輸入密碼",
        "zh_hk": "請重複輸入密碼",
        "en_us": "Please re-enter your password. ",
      } +
      {
        "zh_cn": "请同意我们的隐私条款",
        "zh_tw": "请同意我们的隐私条款",
        "zh_hk": "请同意我们的隐私条款",
        "en_us": "Please agree our term",
      } +
      {
        "zh_cn": "登录",
        "zh_tw": "登入",
        "zh_hk": "登入",
        "en_us": "Sign in",
      } +
      {
        "zh_cn": "注册新用户",
        "zh_tw": "註冊新用戶",
        "zh_hk": "註冊新使用者",
        "en_us": "Sign up",
      } +
      {
        "zh_cn": "忘记密码?",
        "zh_tw": "忘記密碼?",
        "zh_hk": "忘記密碼?",
        "en_us": "Forgot Password?",
      } +
      {
        "zh_cn": "帮助我",
        "zh_tw": "幫助我",
        "zh_hk": "幫助我",
        "en_us": "Help me",
      } +
      {
        "zh_cn": "返回",
        "zh_tw": "返回",
        "zh_hk": "返回",
        "en_us": "Back",
      } +
      {
        "zh_cn": "密码错误!",
        "zh_tw": "密碼錯誤!",
        "zh_hk": "密碼錯誤!",
        "en_us": "Incorrect password!",
      } +
      {
        "zh_cn": "请填写你的邮箱，我们会将重置链接发送至您邮箱",
        "zh_tw": "請填寫您的郵箱，我們會將重置鏈接發送至您郵箱",
        "zh_hk": "請填寫您的郵箱，我們會將重置連結發送至您郵箱",
        "en_us": "Please enter your email address, and we will send the reset link to your email.",
      } +
      {
        "zh_cn": "已发送重置连接到您的邮箱",
        "zh_tw": "已發送重置連接到您的郵箱",
        "zh_hk": "已發送重置連結到您的郵箱",
        "en_us": "sent the reset link to your email.",
      } +
      {
        "zh_cn": "注册成功，欢迎您使用Walle!",
        "zh_tw": "註冊成功，歡迎您使用Walle!",
        "zh_hk": "註冊成功，歡迎您使用Walle!",
        "en_us": "Registration successful. Welcome to use Walle!",
      } +
      {
        "zh_cn": "你可以使用的字数额度不够了，请充值",
        "zh_tw": "您可以使用的字數額度不夠了，請充值",
        "zh_hk": "您可以使用的字數額度不夠了，請充值",
        "en_us": "The words limit available for you has been exhausted. Please recharge to continue using the service. ",
      }  +
      {
        "zh_cn": "内容已保存",
        "zh_tw": "內容已保存",
        "zh_hk": "內容已儲存",
        "en_us": "Document saved.",
      } +
      {
        "zh_cn": "复制全文",
        "zh_tw": "複製全文",
        "zh_hk": "複製全文",
        "en_us": "Copy document",
      } +
      {
        "zh_cn": "内容已复制，可以直接粘贴使用",
        "zh_tw": "內容已複製，可以直接貼上使用",
        "zh_hk": "內容已複製，可以直接貼上使用",
        "en_us": "The content has been copied and can be directly pasted for use.",
      } +
      {
        "zh_cn": "图片地址已复制，可以直接粘贴使用",
        "zh_tw": "圖片地址已複製，可以直接貼上使用",
        "zh_hk": "圖片地址已複製，可以直接貼上使用",
        "en_us": "The images url has been copied and can be directly pasted for use.",
      } +
      {
        "zh_cn": "分享给好友",
        "zh_tw": "分享給好友",
        "zh_hk": "分享給好友",
        "en_us": "Share with friends",
      } +
      {
        "zh_cn": "删除文档",
        "zh_tw": "刪除文件",
        "zh_hk": "刪除文件",
        "en_us": "Delete Document",
      } +
      {
        "zh_cn": "是否删除文档?",
        "zh_tw": "是否刪除文件？",
        "zh_hk": "是否刪除文件？",
        "en_us": "Do you want to delete the document?",
      } +
      {
        "zh_cn": "请输入文档标题",
        "zh_tw": "請輸入文件標題",
        "zh_hk": "請輸入文件標題",
        "en_us": "Please enter the document title.",
      } +
      {
        "zh_cn": "请稍后。。。正在生成字符中。。。",
        "zh_tw": "請稍後...正在生成字符中...",
        "zh_hk": "請稍後...正在生成字符中...",
        "en_us": "Please wait... Generating words now...",
      } +
      {
        "zh_cn": "复制",
        "zh_tw": "複製",
        "zh_hk": "複製",
        "en_us": "Copy",
      } +
      {
        "zh_cn": "撤销",
        "zh_tw": "復原",
        "zh_hk": "復原",
        "en_us": "Undo",
      } +
      {
        "zh_cn": "重做",
        "zh_tw": "取消復原",
        "zh_hk": "取消復原",
        "en_us": "Redo",
      } +
      {
        "zh_cn": "翻译",
        "zh_tw": "翻譯",
        "zh_hk": "翻譯",
        "en_us": "Translate",
      } +
      {
        "zh_cn": "修正改写",
        "zh_tw": "修改",
        "zh_hk": "修改",
        "en_us": "Correction",
      } +
      {
        "zh_cn": "摘要",
        "zh_tw": "摘要",
        "zh_tw": "摘要",
        "zh_hk": "摘要",
        "en_us": "Summarize",
      } +
      {
        "zh_cn": "丰富",
        "zh_tw": "豐富",
        "zh_hk": "豐富",
        "en_us": "Decoration",
      } +
      {
        "zh_cn": "标题",
        "zh_tw": "標題",
        "zh_hk": "標題",
        "en_us": "Title",
      } +
      {
        "zh_cn": "加粗",
        "zh_tw": "粗體",
        "zh_hk": "粗體",
        "en_us": "Bold",
      } +
      {
        "zh_cn": "斜体",
        "zh_tw": "斜體",
        "zh_hk": "斜體",
        "en_us": "Italic",
      } +
      {
        "zh_cn": "下划线",
        "zh_tw": "底線",
        "zh_hk": "底線",
        "en_us": "Underline",
      } +
      {
        "zh_cn": "列表",
        "zh_tw": "列表",
        "zh_hk": "列表",
        "en_us": "List",
      } +
      {
        "zh_cn": "您可以对选中的文本修改:%s...",
        "zh_tw": "您可以修改所選文本:%s...",
        "zh_hk": "您可以修改所選文本:%s...",
        "en_us": " modify the selected:%s...",
      } +
      {
        "zh_cn": "内容太长了，无法使用全局修改，建议重新生成",
        "zh_tw": "內容太長，無法使用全域修改，建議重新生成",
        "zh_hk": "內容太長，無法使用全域修改，建議重新生成",
        "en_us": "The content exceeds 1000 words and cannot be modified. It is recommended to regenerate.",
      } +
      {
        "zh_cn": "如果您对内容不满意可以提出修改意见",
        "zh_tw": "如果您對內容不滿意，可以提出修改意見。",
        "zh_hk": "如果您對內容不滿意，可以提出修改意見。",
        "en_us": "Suggestions for modification.",
      } +
      {
        "zh_cn": "我是%s,你可以继续对我提问",
        "zh_tw": "我是%s，您可以继续向我提问",
        "zh_hk": "我是%s，您可以繼續向我提問",
        "en_us": "I'm %s,You can continue to ask me questions.",
      } +
      {
        "zh_cn": "标题",
        "zh_tw": "标题",
        "zh_hk": "標題",
        "en_us": "Title",
      } +
      {
        "zh_cn": "语言",
        "zh_tw": "语言",
        "zh_hk": "語言",
        "en_us": "Language",
      } +
      {
        "zh_cn": "AI生成内容",
        "zh_tw": "AI生成内容",
        "zh_hk": "AI生成內容",
        "en_us": "AI Generate Content",
      }+
      {
        "zh_cn": "AI生成图片",
        "zh_tw": "AI生成图片",
        "zh_hk": "AI生成圖片",
        "en_us": "AI Generate Images",
      }+
      {
        "zh_cn": "生成数量",
        "zh_tw": "生成数量",
        "zh_hk": "生成數量",
        "en_us": "Variants num",
      }+
      {
        "zh_cn": "所有文档",
        "zh_tw": "所有文档",
        "zh_hk": "所有文檔",
        "en_us": "Documents",
      }+
      {
        "zh_cn": "团队成员",
        "zh_tw": "团队成员",
        "zh_hk": "團隊成員",
        "en_us": "Team Member",
      }+
      {
        "zh_cn": "添加新成员",
        "zh_tw": "添加新成员",
        "zh_hk": "添加新成員",
        "en_us": "Add New Member",
      }+
      {
        "zh_cn": "请输入成员邮箱:abc@abc.com",
        "zh_tw": "请输入成员邮箱:abc@abc.com",
        "zh_hk": "請輸入成員電子郵件:abc@abc.com",
        "en_us": "Member Email:abc@abc.com",
      }+
      {
        "zh_cn": "邀请加入",
        "zh_tw": "邀请加入",
        "zh_hk": "邀請加入",
        "en_us": "Invite",
      }+
      {
        "zh_cn": "已对改成员%s发送邮件，请查收！",
        "zh_tw": "已对该成员%s发送邮件，请查收！",
        "zh_hk": "已對該成員%s發送電子郵件，請查收！",
        "en_us": "Sent an email to %s for invite",
      }+
      {
        "zh_cn": "复制邀请连接",
        "zh_tw": "复制邀请连接",
        "zh_hk": "複製邀請鏈接",
        "en_us": "Copy invite link",
      }+
      {
        "zh_cn": "连接已复制，可以直接粘贴分享给成员",
        "zh_tw": "连接已复制，可以直接粘贴分享给成员",
        "zh_hk": "連接已復制，可以直接粘貼分享給成員",
        "en_us": "The link has been copied and can be directly pasted to share with members. ",
      }+
      {
        "zh_cn": "是否退出该团队?",
        "zh_tw": "是否退出该团队?",
        "zh_hk": "是否退出該團隊?",
        "en_us": "Would you like to quit the team?",
      }+
      {
        "zh_cn": "移除成员",
        "zh_tw": "移除成员",
        "zh_hk": "移除成員",
        "en_us": "Remove member. ",
      }+
      {
        "zh_cn": "是否移除该成员?",
        "zh_tw": "是否移除该成员?",
        "zh_hk": "是否移除該成員?",
        "en_us": "Would you like to remove the member?",
      }+
      {
        "zh_cn": "管理员",
        "zh_tw": "管理员",
        "zh_hk": "管理員",
        "en_us": "Admin",
      }+
      {
        "zh_cn": "成员",
        "zh_tw": "成员",
        "zh_hk": "成員",
        "en_us": "Member",
      }+
      {
        "zh_cn": "简体中文",
        "zh_tw": "简体中文",
        "zh_hk": "簡體中文",
        "en_us": "Simplified Chinese",
      }+
      {
        "zh_cn": "繁体中文",
        "zh_tw": "繁体中文",
        "zh_hk": "繁體中文",
        "en_us": "Traditional Chinese",
      }+
      {
        "zh_cn": "英语",
        "zh_tw": "英语",
        "zh_hk": "英語",
        "en_us": "English",
      }+
      {
        "zh_cn": "法语",
        "zh_tw": "法语",
        "zh_hk": "法語",
        "en_us": "French",
      }+
      {
        "zh_cn": "西班牙语",
        "zh_tw": "西班牙语",
        "zh_hk": "西班牙語",
        "en_us": "Spanish",
      }+
      {
        "zh_cn": "德语",
        "zh_tw": "德语",
        "zh_hk": "德語",
        "en_us": "German",
      }+
      {
        "zh_cn": "意大利语",
        "zh_tw": "意大利语",
        "zh_hk": "義大利語",
        "en_us": "Italian",
      }+
      {
        "zh_cn": "日语",
        "zh_tw": "日语",
        "zh_hk": "日語",
        "en_us": "Japanese",
      }+
      {
        "zh_cn": "韩语",
        "zh_tw": "韩语",
        "zh_hk": "韓語",
        "en_us": "Korean",
      }+
      {
        "zh_cn": "泰语",
        "zh_tw": "泰语",
        "zh_hk": "泰語",
        "en_us": "Thai",
      }+
      {
        "zh_cn": "印尼语",
        "zh_tw": "印尼语",
        "zh_hk": "印尼語",
        "en_us": "Indonesian",
      }+
      {
        "zh_cn": "越南语",
        "zh_tw": "越南语",
        "zh_hk": "越南語",
        "en_us": "Vietnamese",
      }+
      {
        "zh_cn": "严肃",
        "zh_tw": "严肃",
        "zh_hk": "嚴肅",
        "en_us": "Formal",
      }+
      {
        "zh_cn": "轻松",
        "zh_tw": "轻松",
        "zh_hk": "輕鬆",
        "en_us": "Informal",
      }+
      {
        "zh_cn": "幽默",
        "zh_tw": "幽默",
        "zh_hk": "幽默",
        "en_us": "Joyful",
      }+
      {
        "zh_cn": "生动",
        "zh_tw": "生动",
        "zh_hk": "生動",
        "en_us": "Conversational",
      }+
      {
        "zh_cn": "自信",
        "zh_tw": "自信",
        "zh_hk": "自信",
        "en_us": "Confident",
      }+
      {
        "zh_cn": "成人",
        "zh_tw": "成人",
        "zh_hk": "成人",
        "en_us": "Adult",
      }+
      {
        "zh_cn": "青少年",
        "zh_tw": "青少年",
        "zh_hk": "青少年",
        "en_us": "Student",
      }+
      {
        "zh_cn": "小学生",
        "zh_tw": "小学生",
        "zh_hk": "小學生",
        "en_us": "School student",
      }+
      {
        "zh_cn": "幼儿",
        "zh_tw": "幼儿",
        "zh_hk": "幼兒",
        "en_us": "Baby",
      }+
      {
        "zh_cn": "老年人",
        "zh_tw": "老年人",
        "zh_hk": "老年人",
        "en_us": "The Aged",
      }+
      {
        "zh_cn": "未命名的文档",
        "zh_tw": "未命名的文檔",
        "zh_hk": "未命名的文檔",
        "en_us": "Unnamed Document",
      }+
      {
        "zh_cn": "推荐",
        "zh_tw": "推薦",
        "zh_hk": "推薦",
        "en_us": "Popular",
      }+
      {
        "zh_cn": "写作",
        "zh_tw": "寫作",
        "zh_hk": "寫作",
        "en_us": "Writing",
      }+
      {
        "zh_cn": "绘图",
        "zh_tw": "繪圖",
        "zh_hk": "繪圖",
        "en_us": "Images",
      }+
      {
        "zh_cn": "聊天",
        "zh_tw": "聊天",
        "zh_hk": "聊天",
        "en_us": "ChatBot",
      }+
      {
        "zh_cn": "阅读",
        "zh_tw": "閱讀",
        "zh_hk": "閱讀",
        "en_us": "Reading",
      }+
      {
        "zh_cn": "发起自由提问（例：什么是量子力学？）",
        "zh_tw": "發起自由提問（例：什麼是量子力學？）",
        "zh_hk": "發起自由提問（例：什麼是量子力學？）",
        "en_us": "Ask AI question?",
      }+
      {
        "zh_cn": "我想画一个(例：红红的苹果)",
        "zh_tw": "我想畫一個(例：紅紅的蘋果)",
        "zh_hk": "我想畫一個(例：紅紅的蘋果)",
        "en_us": "I want to draw something (e.g. a red apple). ",
      }+
      {
        "zh_cn": "最热门的内容生成工具",
        "zh_tw": "最熱門的內容生成工具",
        "zh_hk": "最熱門的內容生成工具",
        "en_us": "Hottest content generation tool ",
      }+
      {
        "zh_cn": "最热门的图片生成工具",
        "zh_tw": "最熱門的圖片生成工具",
        "zh_hk": "最熱門的圖片生成工具",
        "en_us": "Hottest image generation tool ",
      }+
      {
        "zh_cn": "文字创作机器人",
        "zh_tw": "文字創作機器人",
        "zh_hk": "文字創作機器人",
        "en_us": "Content generation robot",
      }+
      {
        "zh_cn": "图片创作机器人",
        "zh_tw": "圖片創作機器人",
        "zh_hk": "圖片創作機器人",
        "en_us": "Image generation robot ",
      }+
      {
        "zh_cn": "你可以尝试问我任何事情...",
        "zh_tw": "你可以尝试问我任何事情...",
        "zh_hk": "你可以尝试问我任何事情...",
        "en_us": "Ask me anything...",
      } +
      {
        "zh_cn": "你可以接着继续问我...",
        "zh_tw": "你可以接着继续问我...",
        "zh_hk": "你可以接着继续问我...",
        "en_us": "Ask follow up...",
      } +
      {
        "zh_cn": "选一个",
        "zh_tw": "選一個",
        "zh_hk": "選一個",
        "en_us": "Select one",
      } +
      {
        "zh_cn": "处理成功，消耗了%d个字符",
        "zh_tw": "處理成功，消耗了%d個字符",
        "zh_hk": "處理成功，消耗了%d個字符",
        "en_us": "Processed successfully, consumed %d characters",
      } +
      {
        "zh_cn": "解析失败",
        "zh_tw": "解析失敗",
        "zh_hk": "解析失敗",
        "en_us": "Parsing failed",
      } +
      {
        "zh_cn": "请稍等一下，你的资源正在解析中",
        "zh_tw": "請稍等一下，你的資源正在解析中",
        "zh_hk": "請稍等一下，你的資源正在解析中",
        "en_us": "Please wait a moment, your resource is being parsed",
      } +
      {
        "zh_cn": "服务器错误",
        "zh_tw": "服務器錯誤",
        "zh_hk": "服務器錯誤",
        "en_us": "Server Error...",
      } +
      {
        "zh_cn": "添加资源",
        "zh_tw": "添加資源",
        "zh_hk": "添加資源",
        "en_us": "Add Resource",
      } +
      {
        "zh_cn": "请添加文件或网站，开始与他们对话",
        "zh_tw": "請添加文件或網站，開始與他們對話",
        "zh_hk": "請添加文件或網站，開始與他們對話",
        "en_us": "Please add a file or website to start a conversation",
      } +
      {
        "zh_cn": "文件太大了，最大支持20M",
        "zh_tw": "文件太大了，最大支持20M",
        "zh_hk": "文件太大了，最大支持20M",
        "en_us": "Upload file only support below 20Mb",
      } +
      {
        "zh_cn": "解析中...",
        "zh_tw": "解析中...",
        "zh_hk": "解析中...",
        "en_us": "Parsing",
      } +
      {
        "zh_cn": "pdf页数太多了，最多支持100页",
        "zh_tw": "pdf頁數太多了，最多支持100頁",
        "zh_hk": "pdf頁數太多了，最多支持100頁",
        "en_us": "The pdf has too many pages, the maximum is 100 pages",
      } +
      {
        "zh_cn": "正在回答问题，请稍后再发送",
        "zh_tw": "正在回答問題，請稍後再發送",
        "zh_hk": "正在回答問題，請稍後再發送",
        "en_us": "Waiting for answer",
      } +
      {
        "zh_cn": "请输入网址",
        "zh_tw": "請輸入網址",
        "zh_hk": "請輸入網址",
        "en_us": "Please input url",
      } +
      {
        "zh_cn": "新版本升级",
        "zh_tw": "新版本升級",
        "zh_hk": "新版本升級",
        "en_us": "New version upgrade",
      } +
      {
        "zh_cn": "我们有新版本了，快去升级吧！",
        "zh_tw": "我們有新版本了，快去升級吧！",
        "zh_hk": "我們有新版本了，快去升級吧！",
        "en_us": "We have a new version, please upgrade now!",
      }+
      {
        "zh_cn": "分享Walle",
        "zh_tw": "分享Walle",
        "zh_hk": "分享Walle",
        "en_us": "Share Walle",
      }+
      {
        "zh_cn": "电邮联系支持",
        "zh_tw": "电邮联系支持",
        "zh_hk": "電郵聯繫支持",
        "en_us": "Email Support",
      }+
      {
        "zh_cn": "添加到Siri",
        "zh_tw": "添加到Siri",
        "zh_hk": "添加到Siri",
        "en_us": "Add to Siri",
      }+
      {
        "zh_cn": "向Walle提问题",
        "zh_tw": "向Walle提問題",
        "zh_hk": "向Walle提問題",
        "en_us": "Ask Walle AI",
      }+
      {
        "zh_cn": "如果您觉得我们的App用起来还不错，希望能为我们评分！",
        "zh_tw": "如果您覺得我們的App用起來還不錯，希望能為我們評分！",
        "zh_hk": "如果您覺得我們的App用起來還不錯，希望能為我們評分！",
        "en_us": "If you think our app is useful. Your support would be greatly appreciated!",
      }+
      {
        "zh_cn": "评分",
        "zh_tw": "評分",
        "zh_hk": "評分",
        "en_us": "Rating",
      }+
      {
        "zh_cn": "当前页面超出限额，请开启新对话",
        "zh_tw": "當前頁面超出限額，請開啟新對話",
        "zh_hk": "當前頁面超出限額，請開啟新對話",
        "en_us": "The current page exceeds the limit, please open a new conversation",
      }+
      {
        "zh_cn": "我的文档",
        "zh_tw": "我的文檔",
        "zh_hk": "我的文檔",
        "en_us": "My Documents",
      }+
      {
        "zh_cn": "我的文件",
        "zh_tw": "我的文件",
        "zh_hk": "我的文件",
        "en_us": "My Files",
      }+
      {
        "zh_cn": "我的",
        "zh_tw": "我的",
        "zh_hk": "我的",
        "en_us": "Notes",
      }+
      {
        "zh_cn": "我的提示语",
        "zh_tw": "我的提示語",
        "zh_hk": "我的提示語",
        "en_us": "My Prompts",
      }+
      {
        "zh_cn": "添加AI提示",
        "zh_tw": "添加AI提示",
        "zh_hk": "添加AI提示",
        "en_us": "Add AI Prompt",
      }+
      {
        "zh_cn": "提示内容",
        "zh_tw": "提示內容",
        "zh_hk": "提示內容",
        "en_us": "Prompt Content",
      }+
      {
        "zh_cn": "请输入你自己的提示",
        "zh_tw": "請輸入你自己的提示",
        "zh_hk": "請輸入你自己的提示",
        "en_us": "Input your own prompt",
      }+
      {
        "zh_cn": "删除AI提示",
        "zh_tw": "刪除AI提示",
        "zh_hk": "刪除AI提示",
        "en_us": "Delete AI Prompt",
      }+
      {
        "zh_cn": "确定要删除这个AI提示吗？",
        "zh_tw": "確定要刪除這個AI提示嗎？",
        "zh_hk": "確定要刪除這個AI提示嗎？",
        "en_us": "Input your own prompt",
      }+
      {
        "zh_cn": "删除",
        "zh_tw": "刪除",
        "zh_hk": "刪除",
        "en_us": "Delete",
      }+
      {
        "zh_cn": "提交",
        "zh_tw": "提交",
        "zh_hk": "提交",
        "en_us": "Submit",
      }+
      {
        "zh_cn": "分享到微信",
        "zh_tw": "分享到微信",
        "zh_hk": "分享到微信",
        "en_us": "Share to WeChat",
      }+
      {
        "zh_cn": "邀请好友",
        "zh_tw": "邀請好友",
        "zh_hk": "邀請好友",
        "en_us": "Invite Friends",
      }+
      {
        "zh_cn": "您的好友通过您的邀请链接注册后，您将获得5000个字符，您的好友获得10000个字符",
        "zh_tw": "您的好友通過您的邀請鏈接註冊後，您將獲得5000個字符，您的好友獲得10000個字符",
        "zh_hk": "您的好友通過您的邀請鏈接註冊後，您將獲得5000個字符，您的好友獲得10000個字符",
        "en_us": "After your friend registers through your invitation link, you will get 5000 characters, and your friend will get 10000 characters",
      }+
      {
        "zh_cn": "邀请",
        "zh_tw": "邀請",
        "zh_hk": "邀請",
        "en_us": "Invite",
      }+
      {
        "zh_cn": "请输入好友的邮箱",
        "zh_tw": "請輸入好友的郵箱",
        "zh_hk": "請輸入好友的郵箱",
        "en_us": "Please input your friend's email",
      }+
      {
        "zh_cn": "复制邀请链接",
        "zh_tw": "複製邀請連結",
        "zh_hk": "複製邀請連結",
        "en_us": "Copy Link",
      }+
      {
        "zh_cn": "发送邀请链接给有需要的人，邀请他人注册时，请将以下链接发给被邀请者",
        "zh_tw": "發送邀請連結給有需要的人，邀請他人註冊時，請將以下連結發給被邀請者",
        "zh_hk": "發送邀請連結給有需要的人，邀請他人註冊時，請將以下連結發給被邀請者",
        "en_us": "Send the invitation link to those in need. When inviting others to register, please send the following link to the invitee",
      }+
      {
        "zh_cn": "邀请链接",
        "zh_tw": "邀請連結",
        "zh_hk": "邀請連結",
        "en_us": "Invitation Link",
      }+
      {
        "zh_cn": "链接已复制，可以直接粘贴分享给好友",
        "zh_tw": "連結已複製，可以直接貼上分享給好友",
        "zh_hk": "連結已複製，可以直接貼上分享給好友",
        "en_us": "The link has been copied and can be pasted directly to share with friends",
      }+
      {
        "zh_cn": "邀请邮件发送失败",
        "zh_tw": "邀請郵件發送失敗",
        "zh_hk": "邀請郵件發送失敗",
        "en_us": "Failed to send invitation email",
      }+
      {
        "zh_cn": "个人设置",
        "zh_tw": "個人設置",
        "zh_hk": "個人設置",
        "en_us": "Personal Settings",
      }+
      {
        "zh_cn": "你想要我记住关于你的什么？",
        "zh_tw": "你想要我記住關於你的什麼？",
        "zh_hk": "你想要我記住關於你的什麼？",
        "en_us": "What do you want me to remember about you?",
      }+
      {
        "zh_cn": "写下你希望Walle保存在他记忆中的关于你自己的事情，并在整个聊天过程中记住。",
        "zh_tw": "寫下你希望Walle保存在他記憶中的關於你自己的事情，並在整個聊天過程中記住。",
        "zh_hk": "寫下你希望Walle保存在他記憶中的關於你自己的事情，並在整個聊天過程中記住。",
        "en_us": "Write down what you want Walle to remember about yourself and remember it throughout your chat.",
      }+
      {
        "zh_cn": "聊天过程携带上下文",
        "zh_tw": "聊天過程攜帶上下文",
        "zh_hk": "聊天過程攜帶上下文",
        "en_us": "Carry context throughout the chat",
      }+
      {
        "zh_cn": "*开启携带上下文会消耗更多字符",
        "zh_tw": "*開啟攜帶上下文會消耗更多字符",
        "zh_hk": "*開啟攜帶上下文會消耗更多字符",
        "en_us": "*Enabling context will consume more characters",
      }+
      {
        "zh_cn": "保存成功",
        "zh_tw": "保存成功",
        "zh_hk": "保存成功",
        "en_us": "Saved successfully",
      }+
      {
        "zh_cn": "姓名",
        "zh_tw": "姓名",
        "zh_hk": "姓名",
        "en_us": "Name",
      }+
      {
        "zh_cn": "我的名字是 %s，我想你记住我的这些：\n\n1. 我喜欢读书...\n2. 我喜欢音乐...\n3. 喜欢恐怖电影...\n4. 我24岁... \n5. 我对地理感兴趣...",
        "zh_tw": "我的名字是 %s，我想你記住我的這些：\n\n1. 我喜歡讀書...\n2. 我喜歡音樂...\n3. 喜歡恐怖電影...\n4. 我24歲... \n5. 我對地理感興趣...",
        "zh_hk": "我的名字是 %s，我想你記住我的這些：\n\n1. 我喜歡讀書...\n2. 我喜歡音樂...\n3. 喜歡恐怖電影...\n4. 我24歲... \n5. 我對地理感興趣...",
        "en_us": "My name is %s, I want you to remember these about me:\n\n1. I like reading...\n2. I like music...\n3. Like horror movies...\n4. I am 24 years old... \n5. I am interested in geography...",
      }+
      {
        "zh_cn": "我的名字是 %s，我想你记住我的这些：\n\n1. \n2. \n3. \n4. \n5. ",
        "zh_tw": "我的名字是 %s，我想你記住我的這些：\n\n1. \n2. \n3. \n4. \n5. ",
        "zh_hk": "我的名字是 %s，我想你記住我的這些：\n\n1. \n2. \n3. \n4. \n5. ",
        "en_us": "My name is %s, I want you to remember these about me:\n\n1. \n2. \n3. \n4. \n5. ",
      }+
      {
        "zh_cn": "分享邀请链接",
        "zh_tw": "分享邀請鏈接",
        "zh_hk": "分享邀請鏈接",
        "en_us": "Share invitation link",
      }+{
        "zh_cn": "创意",
        "zh_tw": "創意",
        "zh_hk": "創意",
        "en_us": "Creativity",
      }+{
        "zh_cn": "搜索结果",
        "zh_tw": "搜索結果",
        "zh_hk": "搜索結果",
        "en_us": "Search results",
      }+{
        "zh_cn": "没找到相关工具",
        "zh_tw": "沒找到相關工具",
        "zh_hk": "沒找到相關工具",
        "en_us": "No relevant tools found",
      }+{
        "zh_cn": "搜索",
        "zh_tw": "搜索",
        "zh_hk": "搜索",
        "en_us": "Search",
      }+{
        "zh_cn": "输入你想要的工具",
        "zh_tw": "輸入你想要的工具",
        "zh_hk": "輸入你想要的工具",
        "en_us": "Enter the tool you want",
      }+{
        "zh_cn": "以下是根据你提供的照片生成的类似照片：\n",
        "zh_tw": "以下是根據你提供的照片生成的類似照片：\n",
        "zh_hk": "以下是根據你提供的照片生成的類似照片：\n",
        "en_us": "The following are similar photos generated based on the photos you provided:\n",
      }+{
        "zh_cn": "以图生图",
        "zh_tw": "以圖生圖",
        "zh_hk": "以圖生圖",
        "en_us": "Image to image",
      }+{
        "zh_cn": "请选择小于4M的图片",
        "zh_tw": "請選擇小於4M的圖片",
        "zh_hk": "請選擇小於4M的圖片",
        "en_us": "Please select a picture less than 4M",
      }+{
        "zh_cn": "请选择一个正方形图片",
        "zh_tw": "請選擇一個正方形圖片",
        "zh_hk": "請選擇一個正方形圖片",
        "en_us": "Please select a square picture",
      }+{
        "zh_cn": "请选择一个PNG或JPEG格式的图片",
        "zh_tw": "請選擇一個PNG或JPEG格式的圖片",
        "zh_hk": "請選擇一個PNG或JPEG格式的圖片",
        "en_us": "Please select a PNG or JPEG format picture",
      }+{
    "zh_cn": "我是Walle，你的个人AI小助理",
    "zh_tw": "我是Walle，你的个人AI小助理",
    "zh_hk": "我是Walle，你的个人AI小助理",
    "en_us": "I'm Walle, your personal assistant.",
  }+{
    "zh_cn": "开始聊天吧",
    "zh_tw": "开始聊天吧",
    "zh_hk": "开始聊天吧",
    "en_us": "Let's chat!",
  }+{
    "zh_cn": "还没有对话记录",
    "zh_tw": "还没有对话记录",
    "zh_hk": "还没有对话记录",
    "en_us": "No conversations here yet",
  }+{
    "zh_cn": "设置",
    "zh_tw": "设置",
    "zh_hk": "设置",
    "en_us": "Setting",
  }+{
    "zh_cn": "阅读网页",
    "zh_tw": "阅读网页",
    "zh_hk": "阅读网页",
    "en_us": "Read this Page",
  }+{
    "zh_cn": "阅读文件",
    "zh_tw": "阅读文件",
    "zh_hk": "阅读文件",
    "en_us": "Chat with PDF",
  }+{
    "zh_cn": "阅读图片",
    "zh_tw": "阅读图片",
    "zh_hk": "阅读图片",
    "en_us": "Chat with Image",
  }+{
    "zh_cn": "新的聊天",
    "zh_tw": "新的聊天",
    "zh_hk": "新的聊天",
    "en_us": "New chat",
  }+{
    "zh_cn": "分享",
    "zh_tw": "分享",
    "zh_hk": "分享",
    "en_us": "Share",
  }+{
    "zh_cn": "删除聊天",
    "zh_tw": "删除聊天",
    "zh_hk": "删除聊天",
    "en_us": "Delete chat",
  }+{
    "zh_cn": "停止响应",
    "zh_tw": "停止响应",
    "zh_hk": "停止响应",
    "en_us": "Stop",
  }+{
    "zh_cn": "10X 生产力",
    "zh_tw": "10X 生产力",
    "zh_hk": "10X 生产力",
    "en_us": "10X Productivity",
  }+{
    "zh_cn": "GPT-4 访问权限",
    "zh_tw": "GPT-4 访问权限",
    "zh_hk": "GPT-4 访问权限",
    "en_us": "Access to GPT-4",
  }+{
    "zh_cn": "DallE-3 访问权限",
    "zh_tw": "DallE-3 访问权限",
    "zh_hk": "DallE-3 访问权限",
    "en_us": "Access to DallE-3",
  }+{
    "zh_cn": "ChatPDF和网页访问",
    "zh_tw": "ChatPDF和网页访问",
    "zh_hk": "ChatPDF和网页访问",
    "en_us": "Access to chat PDF and web browsing",
  }+{
    "zh_cn": "发挥你的创意，AI绘画",
    "zh_tw": "发挥你的创意，AI绘画",
    "zh_hk": "发挥你的创意，AI绘画",
    "en_us": "Unleash your creativity, AI drawing",
  }+{
    "zh_cn": "按需计费",
    "zh_tw": "按需计费",
    "zh_hk": "按需计费",
    "en_us": "Pay-as-you-go",
  }+{
    "zh_cn": "我们根据你的Token使用数量来计费",
    "zh_tw": "我们根据你的Token使用数量来计费",
    "zh_hk": "我们根据你的Token使用数量来计费",
    "en_us": "We charge based on the number of tokens you use",
  }+{
    "zh_cn": "摘要和阅读你的PDF和网页",
    "zh_tw": "摘要和阅读你的PDF和网页",
    "zh_hk": "摘要和阅读你的PDF和网页",
    "en_us": "Summarize and read your PDFs and webpages",
  }+{
    "zh_cn": "信用卡充值",
    "zh_tw": "信用卡充值",
    "zh_hk": "信用卡充值",
    "en_us": "Stripe/Credit card recharge",
  }+{
    "zh_cn": "支付宝充值",
    "zh_tw": "支付宝充值",
    "zh_hk": "支付宝充值",
    "en_us": "Alipay recharge",
  }+{
    "zh_cn": "阅读这个网址",
    "zh_tw": "阅读这个网址",
    "zh_hk": "阅读这个网址",
    "en_us": "Read this URL",
  }+{
    "zh_cn": "阅读网址",
    "zh_tw": "阅读网址",
    "zh_hk": "阅读网址",
    "en_us": "Read URL",
  }+{
    "zh_cn": "与\"%s\"的聊天",
    "zh_tw": "与\"%s\"的聊天",
    "zh_hk": "与\"%s\"的聊天",
    "en_us": "Chat with \"%s\"",
  }+{
    "zh_cn": "全部机器人",
    "zh_tw": "全部机器人",
    "zh_hk": "全部机器人",
    "en_us": "All bots",
  }+{
    "zh_cn": "用原文语言概括这段文字",
    "zh_tw": "用原文語言概括這段文字",
    "zh_hk": "用原文語言概括這段文字",
    "en_us": "Summarize this text in the original language",
  }+{
    "zh_cn": "将这段文字翻译成",
    "zh_tw": "將這段文字翻譯成",
    "zh_hk": "將這段文字翻譯成",
    "en_us": "Translate this text into ",
  }+{
    "zh_cn": "解释说明",
    "zh_tw": "解释说明",
    "zh_hk": "解释说明",
    "en_us": "Explain",
  }+{
    "zh_cn": "解释这个文本并说明其中使用的任何技术术语",
    "zh_tw": "解释這個文本並說明其中使用的任何技術術語",
    "zh_hk": "解释這個文本並說明其中使用的任何技術術語",
    "en_us": "Explain this text and explain any technical terms used in it",
  }+{
    "zh_cn": "语法",
    "zh_tw": "语法",
    "zh_hk": "语法",
    "en_us": "Grammar",
  }+{
    "zh_cn": "校对并纠正这段文本",
    "zh_tw": "校對並糾正這段文本",
    "zh_hk": "校對並糾正這段文本",
    "en_us": "Proofread and correct this text",
  }+{
    "zh_cn": "你希望对文本进行什么操作？",
    "zh_tw": "你希望對文本進行什麼操作？",
    "zh_hk": "你希望對文本進行什麼操作？",
    "en_us": "What would you like to do with the text?",
  }+{
    "zh_cn": "删除对话",
    "zh_tw": "刪除對話",
    "zh_hk": "刪除對話",
    "en_us": "Delete conversation",
  }+{
    "zh_cn": "你确定要删除此对话吗？",
    "zh_tw": "你確定要刪除此對話嗎？",
    "zh_hk": "你確定要刪除此對話嗎？",
    "en_us": "Are you sure you want to delete this conversation?",
  }+{
    "zh_cn": "正在加载图片，请稍后再发送",
    "zh_tw": "正在加載圖片，請稍後再發送",
    "zh_hk": "正在加載圖片，請稍後再發送",
    "en_us": "Loading pictures, please send again later",
  }+{
    "zh_cn": "重试",
    "zh_tw": "重試",
    "zh_hk": "重試",
    "en_us": "Retry",
  }+{
    "zh_cn": "朗读",
    "zh_tw": "朗讀",
    "zh_hk": "朗讀",
    "en_us": "Read",
  };

  String get i18n => localize(this, _t);

  String fill(List<Object> params) => localizeFill(this, params);

  String plural(value) => localizePlural(value, this, _t);

  String version(Object modifier) => localizeVersion(modifier, this, _t);
}
