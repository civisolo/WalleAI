import 'package:flutter/material.dart';
import '../global.dart';
import '../i118n.dart';

class ReadUrlInfoWidget extends StatefulWidget {
  const ReadUrlInfoWidget({
    super.key,
  });

  @override
  State<ReadUrlInfoWidget> createState() => _ReadUrlInfoWidgetState();
}


class _ReadUrlInfoWidgetState extends State<ReadUrlInfoWidget> {
  var settingBox = GlobalData().settingBox;
  var messagesBox = GlobalData().messagesBox;

  Future<dynamic> _summary() async {
    settingBox.put("summary","url");
  }

  @override
  Widget build(BuildContext context) {
     final bgColor = Theme.of(context).brightness == Brightness.light
        ? 0xFFFFFFFF
        : 0xFF2B2B2B;

    return Container(
      decoration:  BoxDecoration(
        color: Color(bgColor),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      constraints: const BoxConstraints(
        maxHeight: 70,
      ),
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image(image: settingBox.get('web_icon')),
                    Expanded(
                      child: Container(
                        child: Text(
                          settingBox.get('web_title') ?? 'title',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  settingBox.get('web_url') ?? 'url',
                  style: const TextStyle(
                    fontSize: 12,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _summary,
            style: ElevatedButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              minimumSize: const Size(90, 40),
            ),
            child: Text(
              '阅读这个网址'.i18n,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w300),
            ),
          ),
        ],
      ),
    );
  }
}
