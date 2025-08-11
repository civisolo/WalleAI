import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import '../global.dart';
import '../models/query_actions.dart';
import '../models/update_room_messages.dart';

final settingBox = GlobalData().settingBox;

class ChartBottomAction extends StatefulWidget {
  const ChartBottomAction({super.key});

  @override
  State<ChartBottomAction> createState() => _ChartBottomActionState();
}

class _ChartBottomActionState extends State<ChartBottomAction> {
  // 假设每个按钮的宽度是固定的
  final double buttonWidth = 120.0;
  final double buttonSpacing = 8.0; // 按钮之间的间距

  _handleClickAction(String prompt) {
    Logger().d('点击了按钮：$prompt');
    if (prompt == '') {
      // 取消操作
      removeQueryMessage();
      return;
    }
    var query = settingBox.get('query', defaultValue: {});
    query['action'] = prompt;
    settingBox.put('query', query);
    settingBox.put('currentModel', 0);
  }

  @override
  Widget build(BuildContext context) {
    // 获取屏幕宽度
    double screenWidth = MediaQuery.of(context).size.width - 50;

    // 计算可以放置的按钮数量
    int buttonCount = screenWidth ~/ (buttonWidth + buttonSpacing);

    buttonCount =
        actions.length + 1 > buttonCount ? buttonCount : actions.length;

    // 创建按钮列表
    List<Widget> buttons = List.generate(buttonCount + 1, (index) {
      if (index == 0) {
        // 取消操作
        return Padding(
          padding: const EdgeInsets.all(0),
          child: IconButton(
            padding: const EdgeInsets.all(0),
            icon: Icon(
              Icons.close,
              color: Color(Theme.of(context).brightness == Brightness.light
                  ? 0xFF333333
                  : 0xFFFFFFFF),
              size: 16,
            ),
            onPressed: () => _handleClickAction(''),
          ),
        );
      }
      return Padding(
        padding:
            EdgeInsets.only(right: index < buttonCount ? buttonSpacing : 0),
        child: MenuAnchor(
          builder:
              (BuildContext context, MenuController controller, Widget? child) {
            final actionIndex = index - 1;
            return ElevatedButton.icon(
              icon: Icon(
                actions[actionIndex]['icon'] as IconData,
                color: Color(Theme.of(context).brightness == Brightness.light
                    ? 0xFF333333
                    : 0xFFFFFFFF),
                size: 16,
              ),
              onHover: (bool value) {
                debugPrint('onHover: $value');
                if (value && !controller.isOpen) {
                  controller.open();
                } else {
                  controller.close();
                }
              },
              onPressed: () =>
                  _handleClickAction(actions[actionIndex]['prompt'] as String),
              style: ElevatedButton.styleFrom(
                fixedSize: Size(buttonWidth, 36),
                backgroundColor: Color(
                    Theme.of(context).brightness == Brightness.light
                        ? 0xFFF5F5F5
                        : 0xFF2B2B2B),
                padding: const EdgeInsets.symmetric(horizontal: 1),
              ),
              label: Text(
                actions[actionIndex]['name'] as String,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(Theme.of(context).brightness == Brightness.light
                      ? 0xFF333333
                      : 0xFFFFFFFF),
                  fontWeight: FontWeight.normal,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          },
          style: const MenuStyle().copyWith(alignment: const Alignment(-1, -2)),
          menuChildren: [
            Text(
              actions[index - 1]['prompt'] as String,
              style: TextStyle(
                fontSize: 13,
                color: Color(Theme.of(context).brightness == Brightness.light
                    ? 0xFF333333
                    : 0xFFFFFFFF),
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      );
    });
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: ConstrainedBox(
          constraints: const BoxConstraints.expand(
            height: 40,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ...buttons,
              // more 按钮
              buttonCount < actions.length
                  ? PopupMenuButton<Object>(
                      padding: const EdgeInsets.all(0),
                      position: PopupMenuPosition.under,
                      itemBuilder: (BuildContext context) {
                        return actions
                            .sublist(buttonCount)
                            .map((action) => PopupMenuItem(
                                  value: action['id'],
                                  child: Row(
                                    children: [
                                      Icon(
                                        action['icon'] as IconData,
                                        color: Color(
                                            Theme.of(context).brightness ==
                                                    Brightness.light
                                                ? 0xFF333333
                                                : 0xFFFFFFFF),
                                      ),
                                      const SizedBox(
                                        width: 8,
                                      ),
                                      Text(
                                        action['name'] as String,
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Color(
                                              Theme.of(context).brightness ==
                                                      Brightness.light
                                                  ? 0xFF333333
                                                  : 0xFFFFFFFF),
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                  onTap: () => _handleClickAction(
                                      action['prompt'] as String),
                                ))
                            .toList();
                      },
                      child: Icon(
                        Icons.more_vert,
                        color: Color(
                            Theme.of(context).brightness == Brightness.light
                                ? 0xFF333333
                                : 0xFFFFFFFF),
                      ),
                    )
                  : const SizedBox(),
            ],
          )),
    );
  }

  Widget _buildImage() {
    final imageBase64 = settingBox.get("imageBase64");
    if (imageBase64 == null) {
      return const SizedBox();
    }
    final base64Image = imageBase64.split(',').last;
    final unit8List = base64.decode(base64Image);
    final image = MemoryImage(unit8List);
    return Image(
      image: image,
      fit: BoxFit.cover,
    );
  }
}
