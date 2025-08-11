import 'dart:convert';
import 'dart:js_interop';
import 'package:chrome_extension/chrome.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/query_actions.dart' as query_actions;
import 'models/update_room_messages.dart';
import 'service.dart';

void addMessageListener() {
  chrome.runtime.onMessage.listen((e) async {
    String jsonString = e.message.toString();
    debugPrint("json:$jsonString");
    final settingBox = Hive.box('setting');
    Map<String, dynamic> message = jsonDecode(jsonString);
    debugPrint("message:$message");
    if (message['action'] == 'toggle' || message['action'] == 'urlget') {
      debugPrint(message['title']);
      debugPrint(message['url']);
      debugPrint(message['content']);
      settingBox.put('web_title', message['title']);
      settingBox.put('web_url', message['url']);
      settingBox.put('web_content', message['content']);
    } else {
      // Chrome 右键行为
      if (message['q'] != null && message['q'].isNotEmpty) {
        final action = message['action'];
        final validActions = {
          'summarize',
          'translate',
          'explain',
          'grammar'
        };

        if (validActions.contains(action)) {
          settingBox.put('query', {
            'action': query_actions.actions
                .where((element) => element['id'] == action)
                .first['prompt'],
            'text': message['q']
          });
          settingBox.put('currentModel', 0);
        }
      }
      if (message['action'] == 'textSelected') {
        debugPrint("textSelected: ${message['q']}");
        if (settingBox.get("query") != null) {
          removeQueryMessage();
        }
        addQueryMessage(message['q']);
      }
      if (message['action'] == 'selectionCleared' &&
          settingBox.get("query") != null) {
        removeQueryMessage();
        settingBox.delete("query");
      }
      if (message['action'] == 'tabSwitchedBack') {
        getUserUsedToken();
      }
      if (message['action'] == 'getUser') {
        debugPrint("getUserId");
        final userId = settingBox.get('userId');
        final language = settingBox.get('language');
        e.sendResponse.callAsFunction(
            null, {'userId': userId, "language": language}.jsify());
      }
    }
  });
}

