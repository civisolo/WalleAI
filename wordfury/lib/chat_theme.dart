import 'package:flutter/material.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';

DefaultChatTheme WFChatTheme(Color primaryColor, BuildContext context) {
  final bgColor = Theme.of(context).brightness == Brightness.light
      ? Colors.white
      : const Color(0xFF2E2E2E);
  final inputTextColor = Theme.of(context).brightness == Brightness.light
      ? Colors.black
      : Colors.white;
  final secondaryColor = Theme.of(context).brightness == Brightness.light
      ? Colors.white
      : const Color(0xFF2B2B2B);

  return DefaultChatTheme(
    primaryColor: primaryColor,
    secondaryColor: secondaryColor,
    inputTextCursorColor: primaryColor,
    backgroundColor: Theme.of(context).colorScheme.background,
    sentMessageBodyTextStyle:  const TextStyle(
      color: neutral7,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.5,
    ),
    inputBackgroundColor: bgColor,
    inputMargin: const EdgeInsets.only(left: 7, right: 7, bottom: 7),
    inputPadding: const EdgeInsets.fromLTRB(1, 10, 1, 10),
    inputTextColor: inputTextColor,
    inputTextStyle: const TextStyle(fontSize: 15),
    inputBorderRadius: const BorderRadius.all(Radius.circular(10)),
    inputTextDecoration: InputDecoration(
      border: InputBorder.none,
      contentPadding: EdgeInsets.zero,
      isCollapsed: true,
      fillColor: bgColor,
      hoverColor: Colors.transparent,
    ),
    messageBorderRadius: 5,
    messageInsetsHorizontal:16,
    messageInsetsVertical: 12,
  );
}
