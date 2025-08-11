import 'dart:core';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../i118n.dart';
import '../global.dart';
import '../service.dart';
import 'language.dart';
import 'package:in_app_review/in_app_review.dart';

var globalData = GlobalData();

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  final InAppReview _inAppReview = InAppReview.instance;
  final String _appStoreId = '1670871900';

  void _showActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.person),
                title: Text('登出帐户'.i18n),
                onTap: () {
                  globalData.settingBox.put('login', false);
                  context.go('/login');
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete),
                title: Text('删除帐户'.i18n),
                textColor: Colors.red,
                onTap: () {
                  showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: Text('是否删除帐户?'.i18n),
                          actions: <Widget>[
                            ElevatedButton(
                              child: Text('取消'.i18n),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                            ElevatedButton(
                              child: Text('确定'.i18n),
                              onPressed: () async {
                                await deleteUser();
                                globalData.settingBox.put('login', false);
                                Navigator.of(context).context.go('/login');
                              },
                            ),
                          ],
                        );
                      });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: Text("设置".i18n)),
        body: ValueListenableBuilder(
            valueListenable: globalData.settingBox.listenable(),
            builder: (context, box, widget) {
              var darkMode =
                  globalData.settingBox.get('darkMode', defaultValue: false);

              return SafeArea(
                child: Container(
                  child: Stack(
                    children: [
                      ListView(padding: EdgeInsets.zero, children: <Widget>[
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(Icons.email_outlined),
                          ),
                          title: const Text("Email",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                          trailing: Text(box.get('email')),
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(Icons.payment),
                          ),
                          title: Text("立即充值".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                          onTap: () {
                            Navigator.of(context)
                                .context
                                .go('/setting/payment');
                          },
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(Icons.man),
                          ),
                          title: Text("个人设置".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                          onTap: () {
                            Navigator.of(context)
                                .context
                                .go('/setting/personal');
                          },
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: darkMode
                                ? const Icon(Icons.brightness_7)
                                : const Icon(Icons.brightness_4),
                          ),
                          trailing: Switch(
                            value: darkMode,
                            onChanged: (val) {
                              box.put('darkMode', !darkMode);
                            },
                          ),
                          title: Text(darkMode ? "日间模式".i18n : "夜间模式".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(Icons.language),
                          ),
                          trailing: LanguageSwitcher(
                            selectedLanguage: globalData.settingBox
                                .get('language', defaultValue: "English"),
                            onLanguageChanged: (language) {
                              globalData.settingBox.put('language', language);
                            },
                          ),
                          title: Text("内容输出语言".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(FontAwesomeIcons.gear),
                          ),
                          title: Text("帐户管理".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                          onTap: () {
                            _showActionSheet();
                          },
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(Icons.favorite),
                          ),
                          title: Text("帮助我们成长".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                          onTap: () async {
                            if (!kIsWeb && (Platform.isIOS || Platform.isIOS)) {
                              _inAppReview.openStoreListing(
                                  appStoreId: _appStoreId);
                              _inAppReview.requestReview();
                            } else {
                              final uri = Uri.parse("https://wallebot.co");

                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri,
                                    mode: LaunchMode
                                        .externalNonBrowserApplication);
                              } else {
                                throw 'Could not launch ';
                              }
                            }
                          },
                        ),
                        ListTile(
                          leading: Container(
                            padding: const EdgeInsets.only(right: 5),
                            child: const Icon(Icons.share),
                          ),
                          title: Text("分享Walle".i18n,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              )),
                          onTap: () async {
                            Share.share(
                                !kIsWeb && (Platform.isMacOS || Platform.isIOS)
                                    ? "https://apps.apple.com/us/app/id1670871900"
                                    : "https://vgoapp.com",
                                subject: "快来下载Walle吧".i18n);
                          },
                        )
                      ]),
                    ],
                  ),
                ),
              );
            }));
  }
}
