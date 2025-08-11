import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:core';
import 'dart:io';

import 'package:Walle/widgets/chat_message_btm_actions.dart';
import 'package:Walle/widgets/clickable_text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:logger/logger.dart';
import 'package:simple_http_api/simple_http_api.dart';
import 'package:toggle_switch/toggle_switch.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_chat_ui/src/conditional/conditional.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:download/download.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

import '../i118n.dart';
import '../global.dart';
import '../models/Room.dart';
import '../models/Message.dart' as room_message;
import '../service.dart';
import '../utils/generate_object_id.dart';
import '../chat_theme.dart';
import '../widgets/chat_bottom_widget.dart';
import '../widgets/chat_image_message.dart';
import '../widgets/chat_no_message.dart';
import '../models/update_room_messages.dart';

var globalData = GlobalData();
var settingBox = globalData.settingBox;
var messagesBox = globalData.messagesBox;

final List<String> modelList = ['GPT-3.5', 'GPT-4', 'Art'];

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _user = types.User(id: settingBox.get('userId'));
  final TextEditingController _textController = InputTextFieldController();
  final _chatKey = GlobalKey<ChatState>();
  bool _isReceiving = false;
  late Timer timer;
  late Room room;
  String _text = "";
  var cancelToken = TimingToken(const Duration(seconds: 5 * 60));
  var eventSource;

  @override
  void initState() {
    super.initState();
    settingBox.delete("summary");
    globalData.saveMsgIsReceiving(false);
    messagesBox.put("currentRoom", Room()..id = generateMongooseObjectId());
    if (settingBox.get("currentModel") == null) {
      settingBox.put("currentModel", 0);
    }
  }

  @override
  void dispose() {
    super.dispose();
    timer.cancel();
    _text = "";
    _isReceiving = false;
    globalData.saveMsgIsReceiving(false);
    settingBox.delete("summary");
  }

  Future<void> _getAnswer(String? message) async {
    // 如果有消息，滚动到最新消息
    if (_chatKey.currentState!.widget.messages.isNotEmpty) {
      _chatKey.currentState?.scrollToMessage(
        _chatKey.currentState!.widget.messages[0].id,
      );
    }
    setState(() {
      _isReceiving = true;
    });
    globalData.saveMsgIsReceiving(true);
    try {
      // send message to server
      room.messages.insert(
        0,
        room_message.Message(
          id: randomString(),
          text: ".",
          createdAt: DateTime.now(),
          authorId: 'bot',
          type: 'text',
          roomId: room.id,
        ),
      );
      await room.save();
      // 计时，一秒变一次
      timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        // 每次改变text中.的数量 1 2 3 2 1 2 3 2 1 ...
        // debugPrint(timer.tick);
        setState(() {
          if (room.messages.isNotEmpty) {
            room.messages[0].text =
                timer.tick % 3 == 0 ? '.' * 3 : '.' * (timer.tick % 3 + 1);
          }
        });
      });

      room.lastMessage = message!;
      if (room.title.isEmpty) {
        room.title = message;
      }
      await streamFiles();
    } catch (e) {
      Logger().e(e);
      if (room.messages.isNotEmpty) {
        timer.cancel();
        setState(() {
          _isReceiving = false;
          room.messages.removeAt(0);
        });
        globalData.saveMsgIsReceiving(false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("服务器错误".i18n)));
      }
    }
  }

  Future<void> streamFiles() async {
    _text = "";

    String replaced = room.lastMessage;
    String role = "";
    String template = "";
    var model = "";
    var currentModel = settingBox.get("currentModel");
    if (currentModel == 0) {
      model = "gpt3.5";
    } else if (currentModel == 1) {
      model = "gpt4";
    } else if (currentModel == 2) {
      model = "dalle3";
    }
    if (settingBox.get("currentCase") != null) {
      role = settingBox.get("currentCase")["role"] ?? "";
      template = settingBox.get("currentCase")["prompt"] ?? "";
      model = settingBox.get("currentCase")["model"] as String;
    }
    Stream<String> stream;
    cancelToken = TimingToken(const Duration(seconds: 5 * 60));
    if (settingBox.get("summary") != null) {
      eventSource = EventSource(
          Uri.parse("${globalData.severUrl}/gpt/summary"), ApiMethod.post);
      stream = summary(
          settingBox.get("summary") as String, eventSource, cancelToken);
    } else {
      eventSource = EventSource(
          Uri.parse("${globalData.severUrl}/gpt/langgen"), ApiMethod.post);
      stream = chatWithStream(
          room, replaced, model, role, template, eventSource, cancelToken);
    }
    await for (var response in stream) {
      _processText(response, replaced);
    }
  }

  void _processText(String value, String replaced) {
    if (timer.isActive) {
      timer.cancel();
    }
    var r = value.toString();
    if (r == '您的余额不足。。。') {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("你可以使用的字数额度不够了，请充值".i18n)));
    } else {
      setState(() {
        RegExp regex = RegExp(r'\n\n\r\r noteid:(\w+)');
        Match? match = regex.firstMatch(r);
        if (match != null) {
          String noteId = match.group(1)!;
          room.id = noteId;
        }

        String charr = r.replaceAll("\n\n\r\r", '');
        charr = charr.replaceAll("\r", '');
        charr = charr.replaceAll("noteid:${room.id}", '');

        // room.notes = room.notes + charr;
        room.messages[0].text = _text + charr;

        _text = _text + charr;
        if (r.contains('\n\n\r\r')) {
          if (settingBox.get("summary") != null) {
            var questions = [];
            room_message.Message message = room.messages[0];
            var messageSplit = message.text.split('\n');
            Logger().i(messageSplit);
            for (var i = messageSplit.length - 1; i >= 0; i--) {
              if (messageSplit[i].endsWith("?") ||
                  messageSplit[i].endsWith("？")) {
                questions.add(messageSplit[i]);
                messageSplit.removeAt(i);
              } else {
                break;
              }
            }
            questions = questions.reversed.toList();
            var messageText = messageSplit.join('\n');
            var summary = {
              "summary": messageText,
              "questions": questions,
              "noteId": room.id
            };

            message.text = jsonEncode(summary);
            message.type = "summary";
            room.messages[0] = message;
            globalData.deleteSummaryInfo();
          }
          Room newModel = Room();
          newModel.id = room.id;
          newModel.title = room.title;
          newModel.messages = room.messages;
          newModel.usageTokens = replaced.trim().length + _text.trim().length;

          newModel.lastMessageAt = DateTime.now();
          newModel.lastMessage = _text;

          var messages = [];
          messagesBox.keys.toList().forEach((key) {
            if (key != 'currentRoom') {
              messages.add(messagesBox.get(key));
            }
          });

          var currentModel = messages.where((element) => element.id == room.id);
          debugPrint('currentModel: ${currentModel.toString()}');
          if (currentModel.isEmpty) {
            messagesBox.add(newModel);
          } else {
            messagesBox.putAt(
                messagesBox.values.toList().indexOf(currentModel.first),
                newModel);
          }

          getUserUsedToken();
          // }
          setState(() {
            _isReceiving = false;
          });
          globalData.saveMsgIsReceiving(false);
        }
      });
    }
  }

  void _handleSendPressed(types.PartialText message) async {
    if (_isReceiving) {
      // 提示正在接收数据
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("正在回答问题，请稍后再发送".i18n)));
      return;
    }
    final loadingImageMap = settingBox.get("loadingImageMap", defaultValue: {});
    if (loadingImageMap.length > 1) {
      if (loadingImageMap["roomId"] != room.id) {
        loadingImageMap.clear();
        settingBox.put("loadingImageMap", loadingImageMap);
      } else {
        // 提示正在上传图片
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("正在加载图片，请稍后再发送".i18n)));
        return;
      }
    }
    _textController.clear();
    if ((settingBox.get("tokensOfUse") - settingBox.get("tokens")) >= 0) {
      if (settingBox.get("login")) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("你可以使用的字数额度不够了，请充值".i18n)));
        context.go('/setting/payment');
      } else {
        context.go("/login");
      }
      return;
    }

    addQuestion(message.text);
    _getAnswer(message.text);
  }

  void _onMessageTap(BuildContext context, types.Message message) {
    if (message is types.TextMessage) {
      Clipboard.setData(ClipboardData(text: message.text)).then((_) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("内容已复制，可以直接粘贴使用".i18n)));
      });
    }
    if (message is types.ImageMessage && message.author.id != _user.id) {
      final uri = message.metadata?["o"];
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) {
              return Scaffold(
                backgroundColor: Colors.black,
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: Image.network(uri, loadingBuilder:
                              (BuildContext context, Widget child,
                                  ImageChunkEvent? loadingProgress) {
                            if (loadingProgress == null) return child;
                            return SizedBox(
                                height: 200,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Theme.of(context).primaryColor),
                                  ),
                                ));
                          })),
                    ),
                    Positioned(
                      top: 40,
                      right: 20,
                      child: Row(children: [
                        IconButton(
                          icon: const Icon(
                            Icons.save,
                            size: 30,
                            color: Colors.white,
                          ),
                          onPressed: () async {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Theme.of(context).primaryColor),
                                  ),
                                );
                              },
                            );
                            _saveImage(uri);
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.copy,
                            size: 26,
                            color: Colors.white,
                          ),
                          onPressed: () async {
                            Clipboard.setData(ClipboardData(text: uri))
                                .then((_) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text("图片地址已复制，可以直接粘贴使用".i18n)));
                            });
                          },
                        )
                      ]),
                    ),
                  ],
                ),
              );
            },
            fullscreenDialog: true),
      );
    }
  }

  void _saveImage(String image) async {
    final response = await http.get(Uri.parse(image));
    final bytes = response.bodyBytes;

    if (kIsWeb) {
      final stream = Stream.fromIterable(bytes);
      download(stream, image.split('/').last);
      Logger().i('done');
      if (!mounted) return;

      Navigator.of(context).pop();
    } else if (Platform.isMacOS) {
      String? outputFile = await FilePicker.platform.saveFile(
        fileName: 'image${DateTime.now().millisecondsSinceEpoch}.jpg',
      );

      if (outputFile == null) {
        // User canceled the picker
        if (!mounted) return;
        Navigator.of(context).pop();
        return;
      } else {
        final file = File(outputFile);
        await file.writeAsBytes(bytes);
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("图片已保存到${file.path}".i18n)));
        Navigator.of(context).pop();
      }
    } else {
      final directory = Platform.isIOS || Platform.isAndroid
          ? await getTemporaryDirectory()
          : await getDownloadsDirectory();
      final file = File(
          '${directory?.path}/image${DateTime.now().millisecondsSinceEpoch}.jpg');

      await file.writeAsBytes(bytes);

      // 将图像保存到相册（仅适用于iOS和Android）
      if (!kIsWeb && (Platform.isIOS || Platform.isAndroid)) {
        final result = await ImageGallerySaver.saveFile(file.path);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("图片已保存到${file.path}".i18n)));
      Navigator.of(context).pop();
    }
  }

  void stopReceiving() {
    try {
      if (kIsWeb) {
        eventSource.close();
      } else {
        cancelToken.cancel(true);
      }
      if (timer.isActive) {
        timer.cancel();
        room.messages.removeAt(0);
      }
    } catch (e) {
      debugPrint(e.toString());
    }
    Logger().i('stopReceiving');
    globalData.deleteSummaryInfo();
    setState(() {
      _isReceiving = false;
    });
    globalData.saveMsgIsReceiving(false);
  }

  void _deleteMessage(message) {
    // 显示确认框
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("删除对话".i18n),
          content: Text("你确定要删除此对话吗？".i18n),
          actions: <Widget>[
            TextButton(
              child: Text("取消".i18n),
              onPressed: () => Navigator.of(context).pop(), // 关闭对话框
            ),
            TextButton(
              child: Text("删除".i18n),
              onPressed: () {
                Navigator.of(context).pop(true); // 关闭对话框
                message.delete();
                if (message.id ==
                    globalData.messagesBox.get('currentRoom').id) {
                  messagesBox.put(
                      'currentRoom', Room()..id = generateMongooseObjectId());
                }
              },
            ),
          ],
        );
      },
    );
  }

  Drawer _buildDrawer() {
    var tokenmin = globalData.settingBox.get('tokens') > 0
        ? globalData.settingBox.get('tokens') -
            globalData.settingBox.get('tokensOfUse')
        : 0;
    return Drawer(
        child: SafeArea(
            child: Align(
                alignment: Alignment.topLeft,
                child: Column(children: <Widget>[
                  Container(
                      padding: const EdgeInsets.fromLTRB(15.0, 15.0, 15.0, 0.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 6),
                          LinearProgressIndicator(
                            value: globalData.settingBox.get('tokens') > 0
                                ? max(
                                    globalData.settingBox.get('tokensOfUse') /
                                        globalData.settingBox.get('tokens'),
                                    0)
                                : 0,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary),
                          ),
                          Text("字数额度：%d个字符".plural(tokenmin.toString()),
                              style: const TextStyle(
                                fontSize: 12,
                              )),
                        ],
                      )),
                  ListTile(
                    leading: const Icon(Icons.payment),
                    trailing: const Icon(Icons.more_horiz),
                    title: Transform(
                        transform: Matrix4.translationValues(-18, 0.0, 0.0),
                        child: Text('立即充值'.i18n,
                            style: TextStyle(
                                fontSize: 15,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold))),
                    onTap: () {
                      Navigator.of(context).context.go('/setting/payment');
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.edit_square),
                    title: Transform(
                        transform: Matrix4.translationValues(-18, 0.0, 0.0),
                        child: Text('新的聊天'.i18n,
                            style: const TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold))),
                    onTap: () {
                      stopReceiving();
                      messagesBox.put("currentRoom",
                          Room()..id = generateMongooseObjectId());
                      Navigator.pop(context);
                    },
                  ),
                  const Divider(),
                  Expanded(
                    child: ValueListenableBuilder(
                        valueListenable: globalData.messagesBox.listenable(),
                        builder: (context, box, widget) {
                          var messages = [];
                          box.keys.toList().forEach((key) {
                            if (key != 'currentRoom') {
                              messages.add(box.get(key));
                            }
                          });
                          if (messages.isEmpty) {
                            return Center(
                              child: Text("还没有对话记录".i18n),
                            );
                          }
                          return ListView.builder(
                              physics: const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics()),
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                var message = messages.reversed.toList()[index];
                                return Column(
                                  children: <Widget>[
                                    ListTile(
                                      title: Text(
                                        message.title.replaceAll("\n", ""),
                                        style: const TextStyle(
                                          fontSize: 14,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: Container(
                                        child: IconButton(
                                          iconSize: 16,
                                          hoverColor: Colors.transparent,
                                          icon: const Icon(Icons.delete),
                                          onPressed: () =>
                                              _deleteMessage(message),
                                        ),
                                      ),
                                      onTap: () {
                                        stopReceiving();
                                        var room = Room()
                                          ..id = message.id
                                          ..lastMessage = message.lastMessage
                                          ..lastMessageAt =
                                              message.lastMessageAt
                                          ..messages = message.messages
                                          ..title = message.title
                                          ..usageTokens = message.usageTokens;

                                        messagesBox.put('currentRoom',
                                            {"new": true, "room": room});

                                        Navigator.pop(context);
                                      },
                                    ),
                                  ],
                                );
                              });
                        }),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.settings_applications_sharp),
                    trailing: const Icon(Icons.more_horiz),
                    title: Transform(
                        transform: Matrix4.translationValues(-18, 0.0, 0.0),
                        child: Text(globalData.settingBox.get('fullname'),
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold))),
                    onTap: () {
                      context.go("/setting");
                    },
                  ),
                  const SizedBox(height: 10),
                ]))));
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    if (settingBox.get("query") != null &&
        settingBox.get("query")["action"] != null &&
        settingBox.get("query")["text"] != null) {
      final action = settingBox.get("query")["action"];
      final text = settingBox.get("query")["text"];
      _handleSendPressed(types.PartialText(text: action + ": " + text));
      settingBox.delete("query");
    }
    if (settingBox.get("summary") != null && _isReceiving == false) {
      // 生成一个新的房间, 进行对话
      messagesBox.put("currentRoom", Room()..id = generateMongooseObjectId());
      Future.delayed(const Duration(milliseconds: 300), () {
        if (settingBox.get("summary") != null && _isReceiving == false) {
          String title = "";
          if (settingBox.get("fileName") != null) {
            title = settingBox.get("fileName");
          } else if (settingBox.get("web_title") != null) {
            title = settingBox.get("web_title");
          } else if (settingBox.get("web_url") != null) {
            title = settingBox.get("web_url");
          }
          _getAnswer("与\"%s\"的聊天".i18n.fill([title]));
        }
      });
    }
    final inactiveFgColor = Theme.of(context).brightness == Brightness.light
        ? Colors.white
        : Colors.white54;
    final inactiveBgColor = Theme.of(context).brightness == Brightness.light
        ? const Color.fromRGBO(0, 0, 0, 0.3)
        : const Color.fromRGBO(255, 255, 255, 0.3);
    return Scaffold(
      drawer: _buildDrawer(),
      appBar: AppBar(
          systemOverlayStyle: Theme.of(context).brightness == Brightness.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
          title: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ToggleSwitch(
                  minWidth: 80.0,
                  minHeight: 36.0,
                  initialLabelIndex:
                      settingBox.get("currentModel", defaultValue: 0),
                  cornerRadius: 5.0,
                  radiusStyle: true,
                  fontSize: 12.0,
                  totalSwitches: 3,
                  inactiveFgColor: inactiveFgColor,
                  activeBgColor: const [Colors.white],
                  activeFgColor: Theme.of(context).primaryColor,
                  dividerColor: Colors.transparent,
                  inactiveBgColor: inactiveBgColor,
                  labels: modelList,
                  onToggle: (index) {
                    settingBox.put("currentModel", index!);
                  },
                ),
              ]),
          actions: [
            PopupMenuButton(
              itemBuilder: (BuildContext context) {
                return [
                  PopupMenuItem(
                    value: 'new',
                    child: ListTile(
                      trailing: const Icon(Icons.post_add),
                      title: Text('新的聊天'.i18n),
                      onTap: () {
                        stopReceiving();
                        messagesBox.put("currentRoom",
                            Room()..id = generateMongooseObjectId());
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: ListTile(
                      trailing: const Icon(Icons.share),
                      title: Text('分享'.i18n),
                    ),
                    onTap: () {
                      final messageStr = messagesBox
                          .get("currentRoom")
                          .messages
                          .reversed
                          .map((e) => e.text)
                          .join("\n\n");
                      Share.share("${room.title}\n\n$messageStr",
                          subject: room.title);
                    },
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    textStyle: const TextStyle(color: Colors.red),
                    child: ListTile(
                      trailing: const Icon(Icons.delete),
                      title: Text('删除聊天'.i18n),
                      onTap: () {
                        stopReceiving();
                        var currentRoom = messagesBox.get("currentRoom");
                        messagesBox.toMap().forEach((key, value) {
                          if (key != 'currentRoom' &&
                              value.id == currentRoom.id) {
                            value.delete();
                          }
                        });
                        messagesBox.put('currentRoom',
                            Room()..id = generateMongooseObjectId());
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ];
              },
              onSelected: (value) {
                // Handle menu item selection
                debugPrint('Selected: $value');
              },
            ),
            const SizedBox(width: 4),
          ]),
      body: SafeArea(
          child: ValueListenableBuilder(
              valueListenable: messagesBox.listenable(),
              builder: (context, box, _) {
                var message = [];
                if (box.get("currentRoom") != null) {
                  if (box.get("currentRoom") is! Room &&
                      box.get("currentRoom")["new"]) {
                    box.put("currentRoom", box.get("currentRoom")["room"]);
                  } else {
                    room = box.get("currentRoom");
                    message = box.get("currentRoom").messages;

                    if (settingBox.get("query") != null &&
                        settingBox.get("query")["text"] != null &&
                        settingBox.get("query")["action"] == null) {
                      final room = box.get("currentRoom");
                      if (room.messages != null && room.messages.isNotEmpty) {
                        final message = room.messages.first;
                        if (!message.id.startsWith("query")) {
                          settingBox.delete("query");
                        }
                      } else {
                        settingBox.delete("query");
                      }
                    }
                  }
                }

                var messages =
                    message.map(mapMessage).cast<types.Message>().toList();

                // debugPrint("messages: ${messages.toString()}");
                return Stack(
                  children: [
                    Chat(
                      key: _chatKey,
                      messages: messages,
                      customBottomWidget: ChatBottomWidget(
                        onSendPressed: _handleSendPressed,
                        textEditingController: _textController,
                        onStopReceiving: stopReceiving,
                      ),
                      emptyState: ChatNoMessage(),
                      onSendPressed: _handleSendPressed,
                      user: _user,
                      onMessageTap: _onMessageTap,
                      disableImageGallery: true,
                      textMessageOptions:
                          const TextMessageOptions(isTextSelectable: true),
                      l10n: ChatL10nEn(
                        inputPlaceholder: messages.isNotEmpty
                            ? "你可以接着继续问我...".i18n
                            : settingBox.get("currentCase") != null &&
                                    settingBox.get("currentCase")["form"] !=
                                        null
                                ? settingBox.get("currentCase")["form"][0]
                                        ["hint"] ??
                                    "你可以尝试问我任何事情...".i18n
                                : "你可以尝试问我任何事情...".i18n,
                      ),
                      textMessageBuilder: (
                        types.TextMessage message, {
                        required int messageWidth,
                        required bool showName,
                      }) {
                        return FreeTextMessage(message, messages, context);
                      },
                      imageMessageBuilder: (
                        types.ImageMessage message, {
                        required int messageWidth,
                      }) {
                        return FreeImageMessage(
                            message, messages, messageWidth, context);
                      },
                      customMessageBuilder: (
                        types.CustomMessage message, {
                        required int messageWidth,
                      }) {
                        return FreeCustomMessage(
                            message, messages, messageWidth, context);
                      },
                      imageProviderBuilder: (
                          {required String uri,
                          Map<String, String>? imageHeaders,
                          required Conditional conditional}) {
                        if (uri.startsWith("data:")) {
                          final base64Image = uri.split(",").last;
                          final unit8List = base64.decode(base64Image);
                          return MemoryImage(unit8List);
                        } else {
                          return conditional.getProvider(uri,
                              headers: imageHeaders);
                        }
                      },
                      //自定义消息样式
                      theme: WFChatTheme(primaryColor, context),
                    ),
                  ],
                );
              })),
    );
  }

  types.Message mapMessage(e) {
    types.Message message = types.TextMessage(
      author: types.User(id: e.authorId),
      createdAt: e.createdAt.millisecondsSinceEpoch,
      id: e.id,
      text: e.text,
    );
    // Logger().i(e.toJson());
    switch (e.type) {
      case "text":
        if (e.text.startsWith("![Image]")) {
          message = types.ImageMessage(
            author: types.User(id: e.authorId),
            id: e.id,
            name: "",
            size: 0,
            uri: jsonDecode(e.text.split("![Image]")[1])["c"],
            metadata: {
              "text": "",
              "o": jsonDecode(e.text.split("![Image]")[1])["o"]
            },
          );
        }
        break;
      case "image":
        message = types.ImageMessage(
          metadata: {
            "text": e.text,
          },
          author: types.User(id: e.authorId),
          id: e.id,
          name: "",
          size: 0,
          uri: e.imageBase64,
          width: e.width.toDouble(),
          height: e.height.toDouble(),
        );
        break;
      case "summary":
        var summary = jsonDecode(e.text);
        Logger().i(summary);
        message = types.CustomMessage(
          author: types.User(id: e.authorId),
          createdAt: e.createdAt.millisecondsSinceEpoch,
          id: e.id,
          metadata: {
            "type": "summary",
            "summary": summary["summary"],
            "questions": summary["questions"],
          },
        );
      default:
        break;
    }
    return message;
  }

  Widget FreeCustomMessage(types.CustomMessage message,
      List<types.Message> messages, int messageWidth, BuildContext context) {
    if (message.metadata != null && message.metadata?["type"] == "summary") {
      final isLast = messages.first == message;
      var summary = message.metadata?["summary"];
      var questions = message.metadata?["questions"];
      // Logger().i(summary);
      // Logger().i(questions);
      return SizedBox(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20,
                    _isReceiving && messages.first == message ? 16 : 38),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    botMarkdownStyleMessage(summary, context),
                    Container(
                      // 包裹 ListView.builder
                      constraints: const BoxConstraints(maxHeight: 200),
                      margin: const EdgeInsets.only(top: 8),
                      // 设置最大高度，根据实际情况调整
                      child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClickableText(
                                    questions[index],
                                    onTap: () {
                                      if (_chatKey.currentState!.widget.messages
                                          .isNotEmpty) {
                                        _chatKey.currentState?.scrollToMessage(
                                          _chatKey.currentState!.widget
                                              .messages[0].id,
                                        );
                                      }
                                      _textController.text =
                                          questions[index].split(". ")[1];
                                      final trimmedText =
                                          _textController.text.trim();
                                      if (trimmedText != '') {
                                        final partialText = types.PartialText(
                                            text: trimmedText);
                                        _handleSendPressed(partialText);
                                      }
                                    },
                                  ),
                                  if (index != questions.length - 1)
                                    const SizedBox(height: 4)
                                ]);
                          },
                          itemCount: questions.length),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 16,
                right: 18,
                child: MessageBottomActions(
                  message: message,
                  refreshAnswer: isLast
                      ? () {
                          room.messages.removeAt(0);
                          settingBox.put("summary", "retry");
                          _getAnswer("");
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return const SizedBox();
  }

  Widget FreeImageMessage(types.ImageMessage message,
      List<types.Message> messages, int messageWidth, BuildContext context) {
    final isLast = messages.first == message;
    return ChatImageMessage(
      message: message,
      messageWidth: messageWidth,
      imageProviderBuilder: (
          {required String uri,
          Map<String, String>? imageHeaders,
          required Conditional conditional}) {
        if (uri.startsWith("data:")) {
          final base64Image = uri.split(",").last;
          final unit8List = base64.decode(base64Image);
          return MemoryImage(unit8List);
        } else {
          return conditional.getProvider(uri, headers: imageHeaders);
        }
      },
      bottomWidget: MessageBottomActions(
        message: message,
        refreshAnswer: isLast
            ? () {
                // 删除最后一条
                room.messages.removeAt(0);
                _getAnswer(room.messages.first.text);
              }
            : null,
      ),
    );
  }

  Widget FreeTextMessage(types.TextMessage message,
      List<types.Message> messages, BuildContext context) {
    // 判断是不是最后一条消息
    final isLast = messages.first == message;
    if (message.author.id == 'bot') {
      return Stack(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                _isReceiving && messages.first == message ||
                        message.text.startsWith("..")
                    ? 16
                    : 38),
            child: botMarkdownStyleMessage(message.text, context),
          ),
          // 如果是最新的消息
          _isReceiving && messages.first == message ||
                  message.text.startsWith("..")
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      color: Colors.transparent,
                    ),
                  ],
                )
              : Positioned(
                  bottom: 16,
                  right: 18,
                  child: Container(
                    alignment: Alignment.bottomRight,
                    child: MessageBottomActions(
                      message: message,
                      refreshAnswer: isLast
                          ? () {
                              // 删除最后一条
                              room.messages.removeAt(0);
                              _getAnswer(room.messages.first.text);
                            }
                          : null,
                    ),
                  ),
                ),
        ],
      );
    } else {
      return Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              0,
              0,
              0,
              22,
            ),
            child: textSendMessage(message),
          ),
          Positioned(
            bottom: 16,
            right: 12,
            child: MessageBottomActions(
              message: message,
            ),
          ),
        ],
      );
    }
  }

  MarkdownBody botMarkdownStyleMessage(String message, BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge!.color;
    return MarkdownBody(
      selectable: true,
      data: message,
      styleSheetTheme: MarkdownStyleSheetBaseTheme.cupertino,
      styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
        codeblockDecoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4.0),
        ),
        codeblockPadding: const EdgeInsets.all(8.0),
        h2: TextStyle(
          fontSize: 18,
          color: textColor,
        ),
        h1: TextStyle(
          fontSize: 22,
          color: textColor,
        ),
        blockquote: TextStyle(
          fontSize: 16,
          color: textColor,
        ),
        code: TextStyle(
          fontFamily: 'SpaceMono',
          color: Theme.of(context).primaryColor,
          fontSize: 16,
          backgroundColor: Colors.transparent,
        ),
        p: TextStyle(
          fontSize: 16,
          color: textColor,
        ),
        em: TextStyle(
          fontStyle: FontStyle.italic,
          color: textColor,
        ),
        strong: TextStyle(
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
        del: TextStyle(
          decoration: TextDecoration.lineThrough,
          color: textColor,
        ),
      ),
      extensionSet: md.ExtensionSet(
        md.ExtensionSet.gitHubFlavored.blockSyntaxes,
        [md.EmojiSyntax(), ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes],
      ),
    );
  }

  TextMessage textSendMessage(types.TextMessage message) {
    return TextMessage(
      emojiEnlargementBehavior: EmojiEnlargementBehavior.multi,
      hideBackgroundOnEmojiMessages: true,
      message: message,
      showName: false,
      usePreviewData: true,
    );
  }
}
