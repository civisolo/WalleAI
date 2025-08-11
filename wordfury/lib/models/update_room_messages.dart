
import 'package:flutter/cupertino.dart';

import 'Message.dart' as room_message;
import 'package:uuid/uuid.dart';
import '../global.dart';
import '../i118n.dart';


String randomString() {
  return const Uuid().v4();
}

void addQuestion(message) {
  var settingBox = GlobalData().settingBox;
  var messagesBox = GlobalData().messagesBox;
  var room = messagesBox.get("currentRoom");
  room_message.Message msg = room_message.Message(
    id: randomString(),
    text: message,
    createdAt: DateTime.now(),
    authorId: settingBox.get('userId'),
    type: 'text',
    roomId: room.id,
  );
  if (settingBox.get("imageBase64") != null) {
    msg.imageBase64 = settingBox.get("imageBase64");
    msg.type = 'image';
    msg.height = settingBox.get("imageHeight");
    msg.width = settingBox.get("imageWidth");
  }
  room.messages.insert(
    0,
    msg,
  );
  room.lastMessage = message;
  room.lastMessageAt = DateTime.now();
  // 设置title
  if (room.title.isEmpty) {
    room.title = message;
  }
  room.save();
  settingBox.delete("imageBase64");
}

void addQueryMessage(message) {
  var settingBox = GlobalData().settingBox;
  var messagesBox = GlobalData().messagesBox;
  var room = messagesBox.get("currentRoom");
  room_message.Message msg = room_message.Message(
    id: randomString(),
    text: message,
    createdAt: DateTime.now(),
    authorId: "bot",
    type: 'text',
    roomId: room.id,
  );
  room_message.Message msg2 = room_message.Message(
    id: "query${randomString()}",
    text: "你希望对文本进行什么操作？".i18n,
    createdAt: DateTime.now(),
    authorId: "bot",
    type: 'text',
    roomId: room.id,
  );
  room.messages.insertAll(
    0,
    [msg2, msg],
  );
  room.lastMessage = "你希望对文本进行什么操作？".i18n;
  room.lastMessageAt = DateTime.now();
  // 设置title
  if (room.title.isEmpty) {
    room.title = message;
  }
  room.save();
  settingBox.put("query", {"text":message});
}

void removeQueryMessage(){
  debugPrint("removeQueryMessage");
  var settingBox = GlobalData().settingBox;
  var messagesBox = GlobalData().messagesBox;
  settingBox.delete("query");
  var room = messagesBox.get("currentRoom");
  room.messages.removeRange(0,2);
  room.lastMessage = "";
  room.lastMessageAt = DateTime.now();
  room.save();
}