import 'dart:convert';

import 'package:flutter/material.dart';
import '../global.dart';


class ChatBottomImage extends StatefulWidget {
  const ChatBottomImage({super.key});

  @override
  State<ChatBottomImage> createState() => _ChatBottomImageState();
}

class _ChatBottomImageState extends State<ChatBottomImage> {
  final settingBox = GlobalData().settingBox;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: ConstrainedBox(
        constraints: const BoxConstraints.expand(
          height: 100,
        ),
        child: Stack(
          alignment: Alignment.centerRight,
          children: [
            Container(
              width: 120,
              height: 100,
              margin: const EdgeInsets.only(right: 9, top: 9),
              padding: const EdgeInsets.only(bottom: 4, top: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.blueGrey[100],
              ),
              child: Align(
                alignment: Alignment.center,
                child: _buildImage(),
              ),
            ),
            Positioned(
              right: 4,
              top: 4,
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.grey[400]
                      : Colors.grey[300],
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: Color(Theme.of(context).brightness == Brightness.light
                        ? 0xFFFFFFFF
                        : 0xFF333333),
                    size: 14,
                  ),
                  padding: EdgeInsets.zero,
                  focusColor: Colors.blue,
                  hoverColor: Colors.blue,
                  onPressed: () async {
                    settingBox.delete("imageBase64");
                  },
                ),
              ),
            ),
          ],
        ),
      ),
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
