import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:simple_http_api/simple_http_api.dart';
import 'global.dart';
import 'models/Room.dart';
import 'package:http/http.dart' as http;

var globalData = GlobalData();

var settingBox = globalData.settingBox;
var messagesBox = globalData.messagesBox;

Stream<String> chatWithStream(
    Room room,
    String message,
    String model,
    String role,
    String template,
    EventSource eventSource,
    CancelToken cancelToken) async* {
  try {
    String language = settingBox.get('language', defaultValue: "English");
    if (template == '') {
      template = message;
    } else {
      template = template.replaceAll("#{_model.language}", language);
      template = template.replaceAll("#{_model.keyPoint}", message);
    }
    if (role != '') {
      role = role.replaceAll("#{_model.language}", language);
      role = role.replaceAll("#{_model.keyPoint}", message);
      role = role.replaceAll("#{_model.name}", message);
    }
    var requestBody = {
      "title": room.title,
      "prompt": template,
      "room_id": room.id,
      "selected": "",
      "isPrivacy": true,
      "model": model,
      "language": language,
      "role": role
    };

    // debugPrint(room.messages[1].type);
    if (room.messages[1].type == 'image') {
      requestBody['model'] = 'vision';
      requestBody['image_base64'] = room.messages[1].imageBase64!;
    }
    var headers = {
      'Content-Type': 'application/json',
      "Authorization": '${settingBox.get("userId")}',
      "Cache-Control": "no-cache",
      "Accept": "text/event-stream"
    };
    // debugPrint("requestBody: $requestBody");

    eventSource.setHeaders(headers);

    final stream = eventSource.send(
        body: json.encode(requestBody), cancelToken: cancelToken);

    final broadcastStream = stream.asBroadcastStream(
      onCancel: (sub) => {
        eventSource.close(),
      },
      onListen: (sub) => sub.resume(),
    );

    await for (var event in broadcastStream) {
      var value = "";
      if (eventSource.isWeb) {
        value = event.chunk as String;
      } else {
        final encoding = event.getEncoding();
        value = encoding.decode(event.chunk as List<int>);
      }
      debugPrint("value: $value");
      if (value == "error") {
        throw Exception("Error chatting");
      }
      yield value;
    }
    eventSource.close();
  } catch (e) {
    if (e is ApiError && e.type == ErrorType.cancel) {
      debugPrint("catch: $e");
      return;
    }
    debugPrint("catch: $e");
    throw Exception("Error chatting");
  }
}

Stream<String> summary(
    String type, EventSource eventSource, CancelToken cancelToken) async* {
  settingBox.put('currentModel', 0);
  try {
    Map<String, dynamic> requestBody;
    if (type == 'retry') {
      requestBody = {
        "room_id": messagesBox.get('currentRoom').id,
        "reGenerate": true,
      };
    } else if (type == 'url') {
      requestBody = {
        "content": settingBox.get('web_content') ?? "",
        "url": settingBox.get('web_url') ?? "",
        "room_id": messagesBox.get('currentRoom').id,
        "type": type,
      };
    } else {
      requestBody = {
        "file": settingBox.get('fileBase64') ?? "",
        "fileName": settingBox.get('fileName') ?? "",
        "room_id": messagesBox.get('currentRoom').id,
        "type": type,
      };
    }
    String language = settingBox.get('language', defaultValue: "English");
    requestBody['language'] = language;
    Logger().i(requestBody);
    var headers = {
      'Content-Type': 'application/json',
      "Authorization": '${settingBox.get("userId")}',
      "Cache-Control": "no-cache",
      "Accept": "text/event-stream"
    };
    // debugPrint("requestBody: $requestBody");

    eventSource.setHeaders(headers);
    final stream = eventSource.send(
        body: json.encode(requestBody), cancelToken: cancelToken);

    final broadcastStream = stream.asBroadcastStream(
      onCancel: (sub) => {
        eventSource.close(),
      },
      onListen: (sub) => sub.resume(),
    );

    await for (var event in broadcastStream) {
      var value = "";
      if (eventSource.isWeb) {
        value = event.chunk as String;
      } else {
        final encoding = event.getEncoding();
        value = encoding.decode(event.chunk as List<int>);
      }
      debugPrint("value: $value");
      if (value == "error") {
        throw Exception("Error chatting");
      }
      yield value;
    }
    eventSource.close();
  } catch (e) {
    if (e is ApiError && e.type == ErrorType.cancel) {
      debugPrint("catch: $e");
      return;
    }
    debugPrint("catch: $e");
    throw Exception("Error chatting");
  }
}

Future<dynamic> getUserUsedToken() async {
  try {
    if (settingBox.get('login') == false) {
      throw Exception("Unauthorized");
    }
    var response = await http
        .post(Uri.parse("${globalData.severUrl}/gpt/user-tokens"), headers: {
      "Authorization": "${settingBox.get('userId')}",
      "Content-Type": "application/json"
    });

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(utf8.decode(response.bodyBytes));
      if (jsonData['data'].isNotEmpty) {
        settingBox.put('tokensOfUse', jsonData["data"]["usedTokens"]);
        settingBox.put('tokens', jsonData["data"]["tokens"]);
      } else {
        throw Exception(jsonData['msg']);
      }
    } else {
      if (response.statusCode == 401) {
        throw Exception("Unauthorized");
      } else {
        throw Exception("Error updating user used token");
      }
    }
  } catch (e) {
    throw Exception("Error updating user used token");
  }
}

Future<dynamic> updateUserSetting(
    String fullname, String prompt, bool carryContext) async {
  try {
    if (settingBox.get('login') == false) {
      throw Exception("Unauthorized");
    }
    var requestBody = {
      "fullname": fullname,
      "prompt": prompt,
      "carryContext": carryContext
    };

    var response = await http.post(
        Uri.parse("${globalData.severUrl}/users/updateUserSetting"),
        headers: {
          "Authorization": "${settingBox.get('userId')}",
          "Content-Type": "application/json"
        },
        body: jsonEncode(requestBody));

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(utf8.decode(response.bodyBytes));
      if (jsonData['error'] == 'null') {
        settingBox.put('userSystemPrompt', jsonData["user"]["systemPrompt"]);
        settingBox.put('carryContext', jsonData["user"]["carryContext"]);
        settingBox.put('fullname', jsonData["user"]["fullname"]);
      } else {
        throw Exception(jsonData['error']);
      }
    } else {
      if (response.statusCode == 401) {
        throw Exception("Unauthorized");
      } else {
        throw Exception("Error get invitation");
      }
    }
  } catch (e) {
    throw Exception("Error get invitation");
  }
}

Future<dynamic> deleteUser() async {
  var requestBody = {};

  var response =
      await http.post(Uri.parse("${globalData.severUrl}/users/deleteUser"),
          headers: {
            "Authorization": "${settingBox.get('userId')}",
            "Content-Type": "application/json"
          },
          body: jsonEncode(requestBody));

  if (response.statusCode == 200) {
    var jsonData = jsonDecode(utf8.decode(response.bodyBytes));

    if (jsonData['error'] == 'null') {
      settingBox.put('login', false);
    } else {
      settingBox.put('login', false);
    }
  } else {
    settingBox.put('login', false);
  }
  return null;
}

Future<dynamic> getPrompt() async {
  var requestBody = {};

  var response =
      await http.post(Uri.parse("${globalData.severUrl}/users/promptlang"),
          headers: {
            "Authorization": globalData.currentLocale.languageCode,
            "Content-Type": "application/json"
          },
          body: jsonEncode(requestBody));

  if (response.statusCode == 200) {
    var jsonData = jsonDecode(utf8.decode(response.bodyBytes));
    var prompts =
        jsonData["works"].expand((i) => i["cases"] as Iterable).toList();
    prompts.sort((a, b) {
      if (a["model"] == "dalle" && b["model"] != "dalle") {
        return 1;
      } else if (a["model"] != "dalle" && b["model"] == "dalle") {
        return -1;
      }
      return 0;
    });
    prompts.insert(0, {"case": "Walle"});
    settingBox.put('prompts', prompts);
    return prompts;
  }
  return null;
}

Future<dynamic> makeOrder(String? purchaseID, String? productID, String? status,
    String? transactionDate, String? verificationData) async {
  var requestBody = {
    "purchaseID": purchaseID,
    "productID": productID,
    "status": status,
    "transactionDate": transactionDate,
    "verificationData": verificationData,
  };
  var response =
      await http.post(Uri.parse("${globalData.severUrl}/users/makeorder"),
          headers: {
            "Authorization": "${settingBox.get('userId')}",
            "Content-Type": "application/json"
          },
          body: jsonEncode(requestBody));

  if (response.statusCode == 200) {
    var jsonData = jsonDecode(utf8.decode(response.bodyBytes));

    if (jsonData['error'] == 'null') {
      return jsonData['tokens'];
    } else {
      return null;
    }
  }
  return null;
}
