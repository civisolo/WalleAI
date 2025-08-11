import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../global.dart';
import '../i118n.dart';
import 'read_url_info.dart';

final settingBox = GlobalData().settingBox;

class ChatNoMessage extends StatefulWidget {
  const ChatNoMessage({super.key});

  @override
  State<ChatNoMessage> createState() => _ChatNoMessageState();
}

class _ChatNoMessageState extends State<ChatNoMessage> {
  @override
  Widget build(BuildContext context) {
    Logger().d("ChatNoMessage build ${settingBox.get('web_title')}");
    if (settingBox.get('web_content') != null) {
      return InkWell(
        enableFeedback: false,
        onTap: !kIsWeb && (Platform.isIOS || Platform.isAndroid) ? () {
          FocusManager.instance.primaryFocus?.unfocus();
        }: null,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Stack(
            children: [
              const ReadUrlInfoWidget(),
              Positioned(
                right: 0,
                top: 0,
                child: Align(
                  alignment: Alignment.center,
                  child: InkWell(
                    onTap: () {
                      settingBox.put('web_content', null);
                      settingBox.put('web_title', null);
                      settingBox.put('web_url', null);
                    },
                    child: Container(
                      width: 15,
                      height: 15,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.light
                            ? Colors.grey[400]
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: Color(
                            Theme.of(context).brightness == Brightness.light
                                ? 0xFFFFFFFF
                                : 0xFF333333),
                        size: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return InkWell(
      onTap: !kIsWeb && (Platform.isIOS || Platform.isAndroid) ? () {
        FocusManager.instance.primaryFocus?.unfocus();
      }: null,
      child: Padding(
        padding: const EdgeInsets.all(50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "👋",
              style: TextStyle(fontSize: 30, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Text(
              "开始聊天吧".i18n,
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
            const SizedBox(height: 5),
            Text(
              "我是Walle，你的个人AI小助理".i18n,
              style: const TextStyle(fontSize: 20, color: Colors.grey),
            ),
            Expanded(
              child: Center(
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: settingBox.get('darkMode', defaultValue: false)
                        ? Colors.black38
                        : Colors.white,
                    borderRadius: BorderRadius.circular(200),
                    boxShadow: [
                      BoxShadow(
                        color: settingBox.get('darkMode', defaultValue: false)
                            ? Colors.black.withOpacity(0.2)
                            : Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(1, 1),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Image.asset(
                      "assets/images/icon.png",
                      width: 38,
                      height: 38,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
