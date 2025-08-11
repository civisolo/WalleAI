var DB = require('./db');
var fs = require('fs');


fs.readFile('prompt/prompt_zh.json', 'utf8', async (err, data) => {
    var data1 = JSON.parse(data);
    var works = data1.works;
    var i=0;
    for (var work of works) {
        var cases = work.cases;
        var j=0;
        for (var c of cases) {
            c.indexWork = i;
            c.indexCase = j;
            c.work = work.work;
            c.workIcon = work.icon;
            c.lang = "zh";
            await DB.insertAdminPrompt(c);
            j++;
        };
        i++;
    };
    fs.readFile('prompt/prompt_en.json', 'utf8', async (err, data) => {
        var data1 = JSON.parse(data);
        var works = data1.works;
        var n = 0;
        for (var work of works) {
            var cases = work.cases;
            var m = 0;
            for (var c of cases) {
                c.indexWork = n;
                c.indexCase = m;
                c.work = work.work;
                c.workIcon = work.icon;
                c.lang = "en";
                await DB.insertAdminPrompt(c);
                m++;
            };
            n++;
        };
    }
    );
}
);

var writePromptsZh = [
    {
        "title": "👋 写个人介绍",
        "prompt": "你叫什么名字？\n考虑包括：\n- 简短的个人背景\n- 爱好和兴趣\n- 专业经验和抱负"
    },
    {
        "title": "⛱️ 写一篇旅行日记",
        "prompt": "你去了哪里？\n考虑包括：\n- 地点和文化的描述\n- 活动和经验\n- 个人反思和见解"
    },
    {
        "title": "🎤 发表演讲",
        "prompt": "这是什么场合？\n考虑包括：\n- 演讲的目的和宗旨\n- 主要信息和主题\n- 受众和语气"
    },
    {
        "title": "📱 写社交媒体帖子",
        "prompt": "这是什么话题？\n考虑包括：\n- 主要信息和呼叫到行动\n- 相关的哈希标记和处理程序\n- 图像或多媒体"
    },
    {
        "title": "📄 撰写求职信",
        "prompt": "您申请什么职位？\n考虑包括：\n- 简短的个人背景\n- 相关的技能和资格\n- 为什么对该职位感兴趣"
    },
    {
        "title": "💼 撰写商业提案",
        "prompt": "这是什么提案？\n考虑包括：\n- 提案的目的和宗旨\n- 主要交付内容和时间表\n- 预算和所需资源"
    },
    {
        "title": "📨 撰写投诉信",
        "prompt": "什么是问题？\n考虑包括：\n- 问题或情况的描述\n- 对您或他人的影响\n- 希望的结果或解决方案"
    },
    {
        "title": "📧 编写营销电子邮件",
        "prompt": "这是什么邮件？\n考虑包括：\n- 邮件的目的和宗旨\n- 主要信息和呼叫到行动\n- 图像或多媒体"
    },
    {
        "title": "📅 邀请客户参加活动",
        "prompt": "这是什么活动？\n考虑包括：\n- 活动详情和物流\n- 活动的目的和宗旨\n- 主要演讲者和议程事项\n- RSVP及注册信息"
    },
    {
        "title": "👋 介绍新成员",
        "prompt": "新成员是谁？\n考虑包括：\n- 名称和职务\n- 对他们的简要描述\n- 为什么人们应该感到兴奋"
    },
    {
        "title": "👥 团建活动",
        "prompt": "这个活动的目的是什么？\n考虑包括：\n- 活动详情和物流\n- 它将如何使团队受益\n- 团队建设和加强目标"
    },
    {
        "title": "📈 季度业务回顾",
        "prompt": "本季度的亮点是什么？\n考虑包括：\n- 财务表现\n- 主要项目和措施\n- 面临的挑战及其如何克服\n- 下季度的目标"
    },
    {
        "title": "🎉 庆祝里程碑",
        "prompt": "您正在庆祝哪个里程碑？\n考虑包括：\n- 里程碑的重要性\n- 实现它的过程\n- 它对公司/团队的影响"
    },
    {
        "title": "🤝 合作伙伴公告",
        "prompt": "谁是合作伙伴？\n考虑包括：\n- 合作伙伴关系的性质\n- 它将如何使双方受益\n- 未来计划和潜在机会"
    },
    {
        "title": "💼 职位发布",
        "prompt": "这是什么职位？\n考虑包括：\n- 工作职责和要求\n- 所需的资格和技能\n- 公司文化和价值观\n- 福利和补偿"
    },
    {
        "title": "👋 介绍新产品",
        "prompt": "这是什么产品？\n考虑包括：\n- 主要功能和优势\n- 如何解决问题或满足需求\n- 目标受众和市场潜力"
    },
    {
        "title": "📅 活动邀请",
        "prompt": "这是什么活动？\n考虑包括：\n- 活动详情和物流\n- 活动的目的和宗旨\n- 主要演讲者和议程事项\n- RSVP及注册信息"
    },
    {
        "title": "👨‍💼 领导任命",
        "prompt": "这是什么公告？\n考虑包括：\n- 谁被任命？\n- 新职位和职责\n- 如何影响公司/团队\n- 未来计划和愿景"
    }
];

var writePromptsEn = [
    {
        "title": "👋 Write a Personal Introduction",
        "prompt": "What's your name?\nConsider including:\n- Brief personal background\n- Hobbies and interests\n- Professional experience and aspirations"
    },
    {
        "title": "⛱️ Write a Travel Diary",
        "prompt": "Where did you go?\nConsider including:\n- Description of the location and culture\n- Activities and experiences\n- Personal reflections and insights"
    },
    {
        "title": "🎤 Deliver a Speech",
        "prompt": "What's the occasion?\nConsider including:\n- Purpose and theme of the speech\n- Key messages and topics\n- Audience and tone"
    },
    {
        "title": "📱 Write a Social Media Post",
        "prompt": "What's the topic?\nConsider including:\n- Key messages and call to action\n- Relevant hashtags and handles\n- Images or multimedia"
    },
    {
        "title": "📄 Compose a Cover Letter",
        "prompt": "What position are you applying for?\nConsider including:\n- Brief personal background\n- Relevant skills and qualifications\n- Why you're interested in the position"
    },
    {
        "title": "💼 Write a Business Proposal",
        "prompt": "What's the proposal about?\nConsider including:\n- Purpose and objectives of the proposal\n- Key deliverables and timeline\n- Budget and required resources"
    },
    {
        "title": "📨 Draft a Complaint Letter",
        "prompt": "What's the issue?\nConsider including:\n- Description of the problem or situation\n- Impact on you or others\n- Desired outcome or resolution"
    },
    {
        "title": "📧 Compose a Marketing Email",
        "prompt": "What's the email about?\nConsider including:\n- Purpose and objectives of the email\n- Key messages and call to action\n- Images or multimedia"
    },
    {
        "title": "📅 Invite Clients to an Event",
        "prompt": "What's the event about?\nConsider including:\n- Event details and logistics\n- Purpose and objectives of the event\n- Key speakers and agenda items\n- RSVP and registration information"
    },
    {
        "title": "👋 Introduce a New Member",
        "prompt": "Who's the new member?\nConsider including:\n- Name and position\n- Brief description of them\n- Why people should be excited"
    },
    {
        "title": "👥 Team Building Activity",
        "prompt": "What's the purpose of this activity?\nConsider including:\n- Activity details and logistics\n- How it will benefit the team\n- Team building and strengthening goals"
    },
    {
        "title": "📈 Quarterly Business Review",
        "prompt": "What are the highlights of this quarter?\nConsider including:\n- Financial performance\n- Key projects and initiatives\n- Challenges faced and how they were overcome\n- Goals for the next quarter"
    },
    {
        "title": "🎉 Celebrate a Milestone",
        "prompt": "Which milestone are you celebrating?\nConsider including:\n- Significance of the milestone\n- Process of achieving it\n- Impact on the company/team"
    },
    {
        "title": "🤝 Partner Announcement",
        "prompt": "Who's the partner?\nConsider including:\n- Nature of the partnership\n- How it will benefit both parties\n- Future plans and potential opportunities"
    },
    {
        "title": "💼 Job Posting",
        "prompt": "What's the position?\nConsider including:\n- Job responsibilities and requirements\n- Desired qualifications and skills\n- Company culture and values\n- Benefits and compensation"
    },
    {
        "title": "👋 Introduce a New Product",
        "prompt": "What's the product?\nConsider including:\n- Key features and advantages\n- How it solves a problem or meets a need\n- Target audience and market potential"
    },
    {
        "title": "📅 Event Invitation",
        "prompt": "What's the event about?\nConsider including:\n- Event details and logistics\n- Purpose and objectives of the event\n- Key speakers and agenda items\n- RSVP and registration information"
    },
    {
        "title": "👨‍💼 Leadership Appointment",
        "prompt": "What's the announcement?\nConsider including:\n- Who's being appointed?\n- New position and responsibilities\n- How it impacts the company/team\n- Future plans and vision"
    }
]
