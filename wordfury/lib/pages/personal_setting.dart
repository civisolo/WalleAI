import 'dart:core';

import 'package:flutter/material.dart';
import '../i118n.dart';
import '../service.dart';
import '../global.dart';

var globalData = GlobalData();

class PersonalSettingPage extends StatefulWidget {
  const PersonalSettingPage({super.key});

  @override
  PersonalSettingPageState createState() => PersonalSettingPageState();
}

class PersonalSettingPageState extends State<PersonalSettingPage> {
  bool carryContext = true;
  String fullname = globalData.settingBox.get('fullname');
  final TextEditingController _textEditingController = TextEditingController();
  final TextEditingController _textEditingBackController =
      TextEditingController();
  String defaultText = "";
  bool showBack = false;
  GlobalKey inputKey = GlobalKey();
  double inputHeight = 0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    defaultText = "我的名字是 %s，我想你记住我的这些：\n\n1. \n2. \n3. \n4. \n5. "
        .i18n
        .fill([globalData.settingBox.get('fullname')]);
    _textEditingController.text =
        globalData.settingBox.get('userSystemPrompt') ?? defaultText;
    if (_textEditingController.text == defaultText) {
      setState(() {
        showBack = true;
      });
    }
    _textEditingBackController.text =
        "我的名字是 %s，我想你记住我的这些：\n\n1. 我喜欢读书...\n2. 我喜欢音乐...\n3. 喜欢恐怖电影...\n4. 我24岁... \n5. 我对地理感兴趣..."
            .i18n
            .fill([globalData.settingBox.get('fullname')!]);
    carryContext =
        globalData.settingBox.get('carryContext', defaultValue: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 2), () {
        getInputHeight();
      });
    });
    _scrollController.addListener(_onScrollEnd);
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController.removeListener(_onScrollEnd);
    _scrollController.dispose();
  }

  _onScrollEnd() {}

  void getInputHeight() {
    if (inputKey.currentContext != null) {
      final RenderBox cardBox =
          inputKey.currentContext!.findRenderObject()! as RenderBox;
      final cardHeight = cardBox.size.height;
      setState(() {
        inputHeight = cardHeight;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("个人设置".i18n),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () async {
              var text = _textEditingController.text;
              if (_textEditingController.text == defaultText) {
                text = "";
              }
              await updateUserSetting(
                  globalData.settingBox.get('fullname')!, text, carryContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("保存成功".i18n),
                ),
              );
              Future.delayed(const Duration(milliseconds: 500), () {
                Navigator.pop(context);
              });
            },
          ),
        ],
      ),
      body: GestureDetector(
        onTap: () {
          FocusScopeNode currentFocus = FocusScope.of(context);
          if (!currentFocus.hasPrimaryFocus) {
            currentFocus.unfocus();
          }
        },
        child: SingleChildScrollView(
          controller: _scrollController,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                children: [
                  Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "姓名".i18n,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    alignment: Alignment.centerLeft,
                    child: TextField(
                      controller: TextEditingController(
                          text: globalData.settingBox.get('fullname')),
                      style: const TextStyle(
                        fontSize: 15,
                      ),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        globalData.settingBox.put('fullname', value);
                      },
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "你想要我记住关于你的什么？".i18n,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Container(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "写下你希望Walle保存在他记忆中的关于你自己的事情，并在整个聊天过程中记住。".i18n,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Stack(
                    children: [
                      showBack
                          ? Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.grey,
                                  width: 1.0,
                                ),
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                              padding: const EdgeInsets.only(
                                  left: 8.0,
                                  top: 8.0,
                                  bottom: 31.0,
                                  right: 8.0),
                              alignment: Alignment.centerLeft,
                              child: TextField(
                                controller: _textEditingBackController,
                                maxLines: null,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  fillColor: Theme.of(context).scaffoldBackgroundColor,
                                  hoverColor: Theme.of(context).scaffoldBackgroundColor,
                                ),

                              ),
                            )
                          : Container(
                              height: inputHeight + 18,
                            ),
                      Positioned(
                        top: 0,
                        right: 0,
                        left: 0,
                        child: Container(
                          key: inputKey,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.grey,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(8.0),
                            color: Colors.transparent,
                          ),
                          padding: const EdgeInsets.all(8.0),
                          alignment: Alignment.centerLeft,
                          child: TextField(
                            controller: _textEditingController,
                            maxLines: null,
                            style: const TextStyle(
                              fontSize: 14,
                              backgroundColor: Colors.transparent,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              fillColor: Theme.of(context).scaffoldBackgroundColor,
                              hoverColor: Theme.of(context).scaffoldBackgroundColor,
                            ),
                            maxLength: 750,
                            onChanged: (value) {
                              setState(() {
                                _textEditingBackController.text = value;
                              });
                              getInputHeight();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
