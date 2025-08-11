import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import 'package:flutter_chat_ui/src/widgets/state/inherited_user.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;

import '../i118n.dart';
import '../global.dart';

class MessageBottomActions extends StatefulWidget {
  const MessageBottomActions(
      {super.key, required this.message, this.refreshAnswer});

  final types.Message message;
  final Function? refreshAnswer;

  @override
  MessageBottomActionsState createState() => MessageBottomActionsState();
}

class MessageBottomActionsState extends State<MessageBottomActions> {
  GlobalData globalData = GlobalData();

  @override
  Widget build(BuildContext context) {
    var message = widget.message;
    final user = InheritedUser.of(context).user;
    var isSelf = message.author.id == user.id;
    var messageType = message.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (!isSelf &&
              widget.refreshAnswer != null)
            Row(
              children: [
                SizedBox(
                    width: 16,
                    height: 16,
                    child: IconButton(
                      tooltip: "重试".i18n,
                      padding: const EdgeInsets.all(0),
                      icon: const Icon(
                        Icons.refresh,
                        color: Colors.grey,
                        size: 16,
                      ),
                      onPressed: () => widget.refreshAnswer!(),
                    )),
                const SizedBox(width: 8),
              ],
            ),
          if (!isSelf && messageType != types.MessageType.image)
            Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: IconButton(
                    tooltip: "朗读".i18n,
                    padding: const EdgeInsets.all(0),
                    icon: const Icon(
                      Icons.volume_up,
                      color: Colors.grey,
                      size: 16,
                    ),
                    onPressed: () async {
                      var text = "";
                      if(messageType == types.MessageType.text) {
                        text = (message as types.TextMessage).text;
                      } else if(messageType == types.MessageType.custom) {
                        text = message.metadata!['summary'] + message.metadata!['questions'];
                      }
                      await globalData.flutterTts.stop();
                      var result = await globalData.flutterTts
                          .speak(text);
                      if (result == 1) {
                        debugPrint("speak success");
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          SizedBox(
            width: isSelf ? 14 : 16,
            height: isSelf ? 14 : 16,
            child: IconButton(
              tooltip: "复制".i18n,
              padding: const EdgeInsets.all(0),
              icon: Icon(
                isSelf ? Icons.copy : Icons.copy_all,
                color: isSelf ? Colors.white : Colors.grey,
                size: isSelf ? 14 : 16,
              ),
              onPressed: () {
                var text = "";
                if (messageType == types.MessageType.text) {
                  text = (message as types.TextMessage).text;
                } else if (messageType == types.MessageType.image) {
                  text = isSelf
                      ? (message as types.ImageMessage).metadata!['text']
                      : (message as types.ImageMessage).uri;
                } else if (messageType == types.MessageType.custom) {
                  if ((message as types.CustomMessage).metadata!['type'] ==
                      "summary") {
                    text = message.metadata!['summary'];
                  } else {
                    text = message.metadata!['text'];
                  }
                }
                Clipboard.setData(ClipboardData(text: text));
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("内容已复制，可以直接粘贴使用".i18n)));
              },
            ),
          )
        ],
      ),
    );
  }
}
