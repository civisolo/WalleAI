import '../i118n.dart';
import 'package:flutter/material.dart';
import '../global.dart';

List actions = [
  {
    "id": "summarize",
    "icon": Icons.summarize,
    "name": "摘要".i18n,
    "prompt": "用原文语言概括这段文字".i18n
  },
  {
    "id": "translate",
    "icon": Icons.translate,
    "name": "翻译".i18n,
    "prompt": "将这段文字翻译成".i18n +
        GlobalData()
            .settingBox
            .get('language', defaultValue: 'English')
  },
  {
    "id": "explain",
    "icon": Icons.explore,
    "name": "解释说明".i18n,
    "prompt": "解释这个文本并说明其中使用的任何技术术语".i18n
  },
  {
    "id": "grammar",
    "icon": Icons.emoji_objects,
    "name": "语法".i18n,
    "prompt": "校对并纠正这段文本".i18n
  }
];
