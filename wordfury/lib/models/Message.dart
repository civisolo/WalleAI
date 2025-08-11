import 'package:hive_flutter/hive_flutter.dart';

part 'Message.g.dart';

@HiveType(typeId: 3)
class Message extends HiveObject{
  @HiveField(0)
  String id; // id of the message
  @HiveField(1)
  String text; // text of the message
  @HiveField(2)
  String authorId; // id of the author ( userId or bot )
  @HiveField(3)
  DateTime createdAt; // creation time of the message
  @HiveField(4)
  String type; // type of the message (text, image, file)
  @HiveField(5)
  String roomId; // id of the room
  @HiveField(6)
  String? useTool; // tool used to create the message (gpt3.5, gpt4, dalle3)
  @HiveField(7)
  String? prompt; // prompt used to create the message
  @HiveField(8)
  String? imageBase64; // image of the message
  @HiveField(9)
  int? height; // height of the image
  @HiveField(10)
  int? width; // width of the image

  Message({
    required this.id,
    required this.text,
    required this.authorId,
    required this.createdAt,
    required this.type,
    required this.roomId,
    this.useTool,
    this.prompt,
    this.imageBase64,
    this.height,
    this.width,
  });

  Message.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        text = json['text'],
        authorId = json['authorId'],
        createdAt = DateTime.parse(json['createdAt']),
        type = json['type'],
        roomId = json['roomId'],
        useTool = json['useTool'],
        prompt = json['prompt'],
        imageBase64 = json['imageBase64'],
        height = json['height'],
         width = json['width'];

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'authorId': authorId,
        'createdAt': createdAt.toIso8601String(),
        'type': type,
        'roomId': roomId,
        'useTool': useTool,
        'prompt': prompt,
        'imageBase64': imageBase64,
        'height': height,
        'width': width,
      };
}
