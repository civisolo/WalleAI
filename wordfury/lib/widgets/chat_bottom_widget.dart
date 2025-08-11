import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:logger/logger.dart';

import '../models/Room.dart';
import '../utils/generate_object_id.dart';
import './chat_bottom_image.dart';
import 'chat_bottom_input.dart';
import 'chat_bottom_query_action.dart';
import '../i118n.dart';
import '../models/receive_image.dart';
import '../service.dart';
import '../global.dart';

final globalData = GlobalData();
final settingBox = GlobalData().settingBox;

class ChatBottomWidget extends StatefulWidget {
  const ChatBottomWidget(
      {super.key,
      required this.onSendPressed,
      required this.textEditingController,
      required this.onStopReceiving});

  final void Function(types.PartialText) onSendPressed;
  final TextEditingController textEditingController;
  final void Function() onStopReceiving;

  @override
  State<ChatBottomWidget> createState() => _ChatBottomWidgetState();
}

class _ChatBottomWidgetState extends State<ChatBottomWidget> {
  final TextEditingController _urlController = TextEditingController();

  void _handleImagePressed() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      debugPrint('pickedFile: $pickedFile');
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      final result = await receiveImage(pickedFile.path,
          mimeType: pickedFile.mimeType, bytes: bytes);
      if (result != null) {
        debugPrint('result: ${result.message}');
        if (result.message == 'NOT_SUPPORT_IMAGE_FORMAT') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('NOT_SUPPORT_IMAGE_FORMAT'),
            ),
          );
        } else if (result.message == 'IMAGE_TOO_LARGE') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('IMAGE_TOO_LARGE'),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('e: $e');
    }
  }

  void _readFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        // 显示上传界面
        // debugPrint('$_fileLoading + $_hasFile + $_loading');
        Uint8List? fileBytes;
        String? path = "";
        var file = result.files.single;
        if (file.size > 1024 * 1024 * 20) {
          throw "FileSizeTooLarge";
        }
        if (kIsWeb) {
          fileBytes = result.files.first.bytes;
        } else {
          path = result.files.single.path;
        }

        var fileName = result.files.first.name;
        if (!['pdf'].contains(fileName.split('.').last)) {
          throw "FileTypeNotSupport";
        }
        if (fileName.endsWith("pdf")) {
          //计算pdf的页数
          if (path != '') {
            fileBytes = File(path!).readAsBytesSync();
          }
        }
        Uint8List? bytes;
        if (path != null && path != "") {
          bytes = await File(path).readAsBytes();
        } else if (fileBytes != null) {
          bytes = fileBytes;
        }
        settingBox.put('fileBase64', base64Encode(bytes!));
        settingBox.put('fileName', fileName);
        settingBox.put('summary', 'file');
      } else {
        // User canceled the picker
      }
    } catch (e) {
      catchFileError(e);
    }
  }

  void catchFileError(e) {
    // 显示 snackbar
    debugPrint(e.toString());
    // 上传成功后，更新文件列表
    if (e.toString().contains("Unauthorized") || e == "Unauthorized") {
      Logger().e("Unauthorized");
      return;
    }
    if (e.toString().contains("FileTypeNotSupport") ||
        e == "FileTypeNotSupport") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("文件类型不支持".i18n),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (e.toString().contains("PdfPageTooLarge") || e == "PdfPageTooLarge") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("pdf页数太多了，最多支持100页".i18n),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    if (e == "FileSizeTooLarge" || e.toString().contains("FileSizeTooLarge")) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("文件太大了，最大支持20M".i18n),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("解析失败".i18n),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _readWebPage() async {
    var noUrl = false;
    if (kIsWeb) {
      if (settingBox.get('web_url') != null) {
        settingBox.put('summary', "url");
      } else {
        noUrl = true;
      }
    } else {
      noUrl = true;
    }

    if (noUrl) {
      final result = await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text("请输入网址".i18n),
            content: SizedBox(
              width: MediaQuery.of(context).size.width < 600
                  ? MediaQuery.of(context).size.width * 0.8 // 移动设备，宽度为屏幕宽度的 80%
                  : 400, // Mac 端，宽度为 400 像素
              child: TextField(
                controller: _urlController,
                decoration: InputDecoration(
                  hintText: "https://example.com",
                  border: OutlineInputBorder(
                    //添加边框
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(false);
                  _urlController.clear();
                },
                child: Text("取消".i18n),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(_urlController.text);
                },
                child: Text("确定".i18n),
              ),
            ],
          );
        },
      );
      if (result != null && result != false && result != "") {
        _urlController.clear();
        settingBox.put('web_url', result);
        settingBox.put('summary', "url");
      }
    }
  }

  void _showBottomSheet() async {
    var prompts = settingBox.get('prompts');
    prompts ??= await getPrompt();
    // Logger().i(prompts);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            children: [
              Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("全部机器人".i18n, style: const TextStyle(fontSize: 18)),
                    Container(
                      padding: const EdgeInsets.all(0.0),
                      child: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: prompts.length,
                  itemBuilder: (BuildContext context, int index) {
                    final color = prompts[index]['color'];
                    final icon = prompts[index]['icon'];
                    final selected = (settingBox.get("currentCase") != null &&
                            settingBox.get("currentCase")['case'] ==
                                prompts[index]['case']) ||
                        (settingBox.get("currentCase") == null && index == 0);
                    return ListTile(
                      leading: icon != null
                          ? Icon(
                              IconDataSolid(
                                int.parse("0x$icon"),
                              ),
                              color: color != null
                                  ? Color(int.parse(color))
                                  : Theme.of(context).primaryColor)
                          : Image.asset(
                              'assets/images/icon.png',
                              height: 26,
                              width: 26,
                            ),
                      title: Row(children: [
                        Text(prompts[index]['case']),
                        const SizedBox(width: 10),
                        selected
                            ? Icon(Icons.check,
                                color: Theme.of(context).primaryColor)
                            : const SizedBox(width: 0),
                      ]),
                      onTap: () {
                        Navigator.pop(context);
                        if (selected) {
                          return;
                        }
                        if (index == 0) {
                          settingBox.delete("currentCase");
                          settingBox.put("currentModel", 0);
                        } else {
                          settingBox.put('currentCase', prompts[index]);
                          if (prompts[index]['model'] == "gpt") {
                            settingBox.put("currentModel", 0);
                          } else if (prompts[index]['model'] == "dalle") {
                            settingBox.put("currentModel", 2);
                          } else {
                            settingBox.put("currentModel", 1);
                          }
                        }
                        // 创建新房间
                        messagesBox.put("currentRoom",
                            Room()..id = generateMongooseObjectId());
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
      shape: const RoundedRectangleBorder(
        // 设置形状
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)), // 顶部圆角
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // 背景颜色
      isScrollControlled: true,
    );
  }

  void _stopMsgReceive() {
    widget.onStopReceiving();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).brightness == Brightness.light
        ? 0xFF4B4B4B
        : 0xFFFFFFFF;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        settingBox.get("imageBase64") != null
            ? const ChatBottomImage()
            : const SizedBox(),
        settingBox.get("query") != null &&
                (settingBox.get("query")["action"] == null ||
                    settingBox.get("query")["action"] == "")
            ? const ChartBottomAction()
            : const SizedBox(),
        // const ChartBottomAction(),
        Flexible(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 0, top: 2),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      promptsButton(),
                      globalData.getMsgIsReceiving()
                          ? SizedBox(
                              width: 30,
                              height: 22,
                              child: IconButton(
                                padding: const EdgeInsets.fromLTRB(3, 0, 6, 0),
                                onPressed: _stopMsgReceive,
                                icon: Icon(
                                  Icons.pause_circle_outline_outlined,
                                  color: Color(bgColor),
                                ),
                                tooltip: "停止响应".i18n,
                              ),
                            )
                          : const SizedBox(),
                      if (settingBox.get("currentCase") == null)
                        IconButton(
                          icon: Icon(
                            Icons.import_contacts_outlined,
                            color: Color(bgColor),
                          ),
                          tooltip: kIsWeb ? "阅读网页".i18n : "阅读网址".i18n,
                          onPressed: _readWebPage,
                        ),
                      if (settingBox.get("currentCase") == null)
                        SizedBox(
                          width: 29,
                          height: 22,
                          child: IconButton(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.fromLTRB(7, 0, 6, 0),
                            icon: Icon(
                              FontAwesomeIcons.filePdf,
                              size: 20,
                              color: Color(bgColor),
                            ),
                            tooltip: "阅读文件".i18n,
                            onPressed: _readFile,
                          ),
                        ),
                      if (settingBox.get("currentCase") == null)
                        IconButton(
                          padding: const EdgeInsets.all(0),
                          icon: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: Color(bgColor),
                            size: 24,
                          ),
                          tooltip: "阅读图片".i18n,
                          onPressed: _handleImagePressed,
                        ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      _stopMsgReceive();
                      messagesBox.put("currentRoom",
                          Room()..id = generateMongooseObjectId());
                    },
                    icon: Icon(
                      Icons.add_comment_rounded,
                      color: Theme.of(context).primaryColor,
                    ),
                    tooltip: "新的聊天".i18n,
                  )
                ]),
          ),
        ),
        ChatBottomInput(
          onSendPressed: widget.onSendPressed,
          options: ChatBottomInputOptions(
            sendButtonVisibilityMode: SendButtonVisibilityMode.always,
            inputClearMode: InputClearMode.never,
            textEditingController: widget.textEditingController,
          ),
        ),
      ],
    );
  }

  Widget promptsButton() {
    final bgColor = Theme.of(context).brightness == Brightness.light
        ? 0xFF4B4B4B
        : 0xFFFFFFFF;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
      child: OutlinedButton(
        onPressed: _showBottomSheet,
        style: ButtonStyle(
          shape: MaterialStateProperty.all(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          )),
          padding: MaterialStateProperty.all(const EdgeInsets.only(
            left: 8,
            right: 2,
            top: 2,
            bottom: 2,
          )),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            settingBox.get("currentCase") != null &&
                    settingBox.get("currentCase")["icon"] != null
                ? Icon(
                    IconDataSolid(
                      int.parse("0x${settingBox.get("currentCase")["icon"]}"),
                    ),
                    size: 16,
                    color: settingBox.get("currentCase")["color"] != null
                        ? Color(
                            int.parse(settingBox.get("currentCase")["color"]))
                        : Theme.of(context).primaryColor)
                : Image.asset(
                    'assets/images/icon.png',
                    height: 26,
                    width: 26,
                  ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                  '${settingBox.get("currentCase")?['case'] ?? "Walle"}',
                  style: TextStyle(fontSize: 14, color: Color(bgColor)),
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }
}
