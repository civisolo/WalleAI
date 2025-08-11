
import 'package:flutter/material.dart';
import '../global.dart';
import './chat.dart';

var globalData = GlobalData();

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {


  @override
  Widget build(BuildContext context) {
    return const ChatPage();
  }
}
