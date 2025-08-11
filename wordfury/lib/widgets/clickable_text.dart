import 'package:flutter/material.dart';

class ClickableText extends StatefulWidget {
  const ClickableText(this.text, {super.key, required this.onTap});
  final Function onTap;
  final String text;
  @override
  ClickableTextState createState() => ClickableTextState();
}

class ClickableTextState extends State<ClickableText> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: () {
          widget.onTap();
        },
        child: Text(
          widget.text,
          style: TextStyle(
            decoration: _isHovered ? TextDecoration.underline : TextDecoration.none,
            color: const Color(0xFF3872E0),
          ),
        ),
      ),
    );
  }
}