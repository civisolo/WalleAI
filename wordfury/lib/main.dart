import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:i18n_extension/i18n_widget.dart';
import 'package:uni_links/uni_links.dart';
import 'models/Room.dart';
import '/models/Message.dart';
import 'models/receive_image.dart';
import 'pages/home.dart';
import 'pages/login.dart';
import 'pages/payment.dart';
import 'pages/setting.dart';
import 'pages/personal_setting.dart';
import 'models/update_room_messages.dart';
import 'service.dart';
import 'utils/generate_object_id.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:share_handler/share_handler.dart';
import 'global.dart';
import 'native_worker.dart'
    if (dart.library.html) 'web_worker.dart'
    if (dart.library.io) 'native_worker.dart';

var globalData = GlobalData();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(MessageAdapter());
  Hive.registerAdapter(RoomAdapter());
  await Hive.openBox('setting');
  await Hive.openBox('messages');

  if (kIsWeb) {
    try{
      addMessageListener();
    }catch(e){
      debugPrint(e.toString());
    }
  }
  // Future.delayed(const Duration(seconds: 5), (){
  //   // addQueryMessage("hhhh");
  //
  //   Logger().i("ttttt");
  //   var settingBox = Hive.box('setting');
  //   settingBox.put('web_title', "title1");
  //   settingBox.put('web_url', "https://www.baidu.com");
  //   settingBox.put('web_content', "");
  //
  // });

  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

  final String languageCode =
      WidgetsBinding.instance.window.locale.languageCode;
  String language = globalData.settingBox.get('language', defaultValue: '');
  debugPrint("language:$languageCode");
  if (languageCode == 'zh') {
    debugPrint(
        "${WidgetsBinding.instance.window.locale.countryCode} ${WidgetsBinding.instance.window.locale.languageCode}");

    if (WidgetsBinding.instance.window.locale.countryCode == "HK") {
      globalData.currentLocale = const Locale('zh', 'HK');
      if (language == '') {
        globalData.settingBox.put('language', "Traditional Chinese");
      }
    } else if (WidgetsBinding.instance.window.locale.countryCode == "TW") {
      globalData.currentLocale = const Locale('zh', 'HK');
      if (language == '') {
        globalData.settingBox.put('language', "Traditional Chinese");
      }
    } else {
      globalData.currentLocale = const Locale('zh', 'CN');
      if (language == '') {
        globalData.settingBox.put('language', "Simplified Chinese");
      }
    }
  } else {
    globalData.currentLocale = const Locale('en', 'US');
    if (language == '') {
      globalData.settingBox.put('language', "English");
    }
  }

  runApp(const MyApp());
}

final _router = GoRouter(
    routes: [
      GoRoute(
          path: '/',
          builder: (context, state) => I18n(child: const MyHomePage()),
          routes: [
            GoRoute(
                path: 'setting',
                builder: (context, state) => I18n(child: const SettingPage()),
                routes: [
                  GoRoute(
                    path: 'personal',
                    builder: (context, state) =>
                        I18n(child: const PersonalSettingPage()),
                  ),
                  GoRoute(
                    path: 'payment',
                    builder: (context, state) =>
                        I18n(child: const PaymentPage()),
                  )
                ])
          ]),
      GoRoute(
        path: '/login',
        builder: (context, state) => I18n(child: const LoginScreen()),
      ),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      var settingBox = Hive.box('setting');
      if (!settingBox.get('login', defaultValue: false)) {
        return '/login';
      } else {
        return null;
      }
    });

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    initPlatformState();
    if (!kIsWeb && (Platform.isIOS || Platform.isMacOS)) {
      _initUniLinks();
    }
    getPrompt();
    getUserUsedToken();
  }

  late StreamSubscription _sub;
  SharedMedia? media;

  Future<void> _initUniLinks() async {
    _sub = uriLinkStream.listen((Uri? uri) {
      // Use the uri and warn the user, if it is not correct
      if (uri != null && uri.scheme == 'wallebot') {
        debugPrint("uri:$uri");
        messagesBox.put("currentRoom", Room()..id = generateMongooseObjectId());
        var settingBox = Hive.box('setting');
        String? urlValue = uri.queryParameters['url'];
        String decodedUrl = Uri.decodeComponent(urlValue!);
        debugPrint("url:$decodedUrl");
        String? titleValue = uri.queryParameters['title'];
        String decodedTitle = titleValue!;
        debugPrint("title:$decodedTitle");
        String? contentValue = uri.queryParameters['content'];
        String decodedContent = contentValue!;
        debugPrint(decodedContent);
        settingBox.put('web_title', decodedTitle);
        settingBox.put('web_url', decodedUrl);
        if (decodedContent != '') {
          settingBox.put('web_content', decodedContent);
        }
      }
    }, onError: (err) {
      // Handle exception by warning the user their action did not succeed
    });
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    if (!kIsWeb && (Platform.isIOS || Platform.isAndroid)) {
      final handler = ShareHandler.instance;
      media = await handler.getInitialSharedMedia();
      debugPrint("medias:$media");

      handler.sharedMediaStream.listen((SharedMedia media) async {
        if (!mounted) return;
        debugPrint("media:$media");
        debugPrint("conversationIdentifier:${media.conversationIdentifier}");
        debugPrint("content:${media.content}");
        debugPrint("attachments:${media.attachments}");

        debugPrint("length:${media.attachments?.length}");
        if (media.attachments?.length != null) {
          for (var attachment in media.attachments!) {
            debugPrint("type:${attachment?.type}");
            debugPrint("path:${attachment?.path}");
            if (attachment?.type == SharedAttachmentType.image) {
              if (attachment?.path == null) {
                return;
              }
              final result = await receiveImage(attachment!.path);
              if (result != null) {
                if (result.message == 'NOT_SUPPORT_IMAGE_FORMAT') {
                  debugPrint('IMAGE_TOO_LARGE');
                } else if (result.message == 'IMAGE_TOO_LARGE') {
                  debugPrint('IMAGE_TOO_LARGE');
                }
              }
              break;
            }
          }
        }
        if (media.content != null && media.content != '') {
          if (media.content!.startsWith("http")) {
            // 打开新对话
            messagesBox.put(
                "currentRoom", Room()..id = generateMongooseObjectId());
            var settingBox = Hive.box('setting');
            settingBox.put('web_title', media.content);
            settingBox.put('web_url', media.content);
            settingBox.put('web_content', "");
          } else {
            addQueryMessage(media.content);
          }
        }
        setState(() {
          this.media = media;
        });
      });
      if (!mounted) return;

      setState(() {
        // _platformVersion = platformVersion;
      });
    }
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: Hive.box('setting').listenable(),
        builder: (context, box, widget) {
          var darkMode = box.get('darkMode', defaultValue: false);

          return MaterialApp.router(
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', 'US'),
              Locale('zh', 'CN'),
              Locale('zh', 'HK'),
              Locale('zh', 'TW'),
            ],
            locale: globalData.currentLocale,
            themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
            title: 'Walle ChatBot',
            theme: FlexThemeData.light(
              scheme: FlexScheme.deepPurple,
              primary: const Color(0xff7d67e1),
              background: const Color(0xfff4f4f4),
              scaffoldBackground: const Color(0xfff4f4f4),
            ).copyWith(
              dividerTheme: const DividerThemeData(
                thickness: 0.8,
              ),
              cardTheme: const CardTheme(
                color: Color(0xfff4f4f4),
              ),
              textSelectionTheme: TextSelectionThemeData(
                selectionColor: FlexThemeData.light(
                  scheme: FlexScheme.deepPurple,
                ).colorScheme.secondary.withOpacity(0.4),
              ),
            ),
            // The Mandy red, dark theme.
            darkTheme: FlexThemeData.dark(
              scheme: FlexScheme.deepPurple,
              primary: const Color(0xff7d67e1),
              background: const Color(0xff353535),
              scaffoldBackground: const Color(0xff353535),
              appBarBackground: const Color(0xff353535),
            ).copyWith(
              cardTheme: const CardTheme(
                color: Color(0xff353535),
              ),
              dividerTheme: const DividerThemeData(
                thickness: 0.8,
              ),
              textSelectionTheme: TextSelectionThemeData(
                selectionColor: FlexThemeData.dark(
                  scheme: FlexScheme.deepPurple,
                ).colorScheme.secondary.withOpacity(0.4),
              ),
            ),
            debugShowCheckedModeBanner: false,

            routerConfig: _router,
          );
        });
  }
}
