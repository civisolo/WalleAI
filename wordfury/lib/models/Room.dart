import 'package:hive/hive.dart';
import '../global.dart';
import 'Message.dart';
part 'Room.g.dart';

var globalData = GlobalData();

@HiveType(typeId: 2)
class Room extends HiveObject{
  @HiveField(0)
  String id=""; // id of the room
  @HiveField(1)
  DateTime createdAt=DateTime.now(); // creation time of the room
  @HiveField(2)
  String title = ''; // title of the room
  @HiveField(3)
  List<Message> messages=[]; // messages of the room
  @HiveField(4)
  int usageTokens=0; // number of tokens used in the room
  @HiveField(5)
  DateTime lastMessageAt=DateTime.now(); // last message time of the room
  @HiveField(6)
  String lastMessage=""; // last message of the room

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'title': title,
    'messages': messages.map((e) => e.toJson()).toList(),
    'usageTokens': usageTokens,
    'lastMessageAt': lastMessageAt.toIso8601String(),
    'lastMessage': lastMessage,
  };
}