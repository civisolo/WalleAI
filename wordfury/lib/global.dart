import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
class GlobalData {
  static GlobalData? _instance;

  factory GlobalData() => _instance ??= GlobalData._();
  GlobalData._();
  String severUrl = kReleaseMode ? "https://wallebot.co" : "http://127.0.0.1:8009";
  var settingBox = Hive.box('setting');
  var messagesBox = Hive.box('messages');
  FlutterTts flutterTts = FlutterTts();
  Locale currentLocale=const Locale('en','US');

  void saveMsgIsReceiving(bool isReceiving) {
    settingBox.put('isReceiving', isReceiving);
  }

  bool getMsgIsReceiving() {
    return settingBox.get('isReceiving') ?? false;
  }

  void deleteSummaryInfo(){
    if(settingBox.get('summary') != null) {
      settingBox.delete('summary');
      settingBox.delete('fileName');
      settingBox.delete('fileBase64');
      settingBox.delete('web_title');
      settingBox.delete('web_url');
      settingBox.delete('web_content');
    }
  }
}
