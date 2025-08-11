import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_login/flutter_login.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../global.dart';
import '../i118n.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

var globalData = GlobalData();

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  Duration get loginTime => const Duration(milliseconds: 2250);

  Future<String?> _authUser(LoginData data) async{
    var requestBody = {
      "email":data.name,
      "password": data.password,
    };

    var response = await http.post(Uri.parse("${globalData.severUrl}/users/signin"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody));

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(utf8.decode(response.bodyBytes));

      if(jsonData['error']=='null'){
         globalData.settingBox.put('login',true);
         globalData.settingBox.put('userId',jsonData['userId']);
         globalData.settingBox.put('teamId',jsonData['teamId']);
           globalData.settingBox.put('email',jsonData['email']);
           globalData.settingBox.put('fullname',jsonData['fullname']);
         globalData.settingBox.put('tokens',jsonData['tokens']);
         globalData.settingBox.put('tokensOfUse',jsonData['tokensOfUse']);

        return null;
      }else if(jsonData['error']=='non'){
        return '用户不存在'.i18n;
      }else{
        return '密码不正确或帐户不存在'.i18n;
      }
    } else {
      return '密码不正确'.i18n;
    }
  }

  Future<String?> _signupUser(SignupData data) async{

    var requestBody = {
      "email":data.name,
      "password": data.password,
      "fullname": data.additionalSignupData!['fullname'],
    };

    var response = await http.post(Uri.parse("${globalData.severUrl}/users/signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody));

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(utf8.decode(response.bodyBytes));

      if(jsonData['error']=='null'){
        globalData.settingBox.put('login',true);
        globalData.settingBox.put('userId',jsonData['userId']);
        globalData.settingBox.put('teamId',jsonData['teamId']);
        globalData.settingBox.put('email',jsonData['email']);
        globalData.settingBox.put('fullname',jsonData['fullname']);
        globalData.settingBox.put('tokens',jsonData['tokens']);
        globalData.settingBox.put('tokensOfUse',jsonData['tokensOfUse']);

        return null;
      }else{
        return '用户已存在或服务器错误'.i18n;
      }
    } else {
      return null;
    }
  }

  Future<String?> _recoverPassword(String name) async{
    var requestBody = {
      "email":name,
    };

    var response = await http.post(Uri.parse("${globalData.severUrl}/users/forgot"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(requestBody));

    if (response.statusCode == 200) {
      var jsonData = jsonDecode(utf8.decode(response.bodyBytes));
      if(jsonData['error']=='null'){

        return null;
      }else if(jsonData['error']=='non'){
        return '用户不存在'.i18n;
      }else{
        return '用户不存在'.i18n;
      }
    } else {
      return '用户不存在'.i18n;
    }
  }



  @override
  Widget build(BuildContext context) {


    return FlutterLogin(
      title: '欢迎使用WALLE'.i18n,
      logo:const AssetImage('assets/images/icon.png'),
      onLogin: _authUser ,
      onSignup: _signupUser,
      loginProviders: !kIsWeb && (Platform.isIOS || Platform.isMacOS)?[
        LoginProvider(
          button: Buttons.appleDark,
          label: 'Sign in with Apple',
          callback: () async {
            final credential = await SignInWithApple.getAppleIDCredential(
              scopes: [
                AppleIDAuthorizationScopes.email,
                AppleIDAuthorizationScopes.fullName,
              ],
              webAuthenticationOptions: WebAuthenticationOptions(
                // TODO: Set the `clientId` and `redirectUri` arguments to the values you entered in the Apple Developer portal during the setup
                clientId:
                'com.vgoapp.wordfury',

                redirectUri:
                // For web your redirect URI needs to be the host of the "current page",
                // while for Android you will be using the API server that redirects back into your app via a deep link
                kIsWeb
                    ? Uri.parse('https://vgoapp.com/users/signWithApple')
                    : Uri.parse('https://vgoapp.com/users/signWithApple'),
              ),
              // TODO: Remove these if you have no need for them
              // nonce: 'walle-nonce',
              // state: 'walle-state',
            );
            print("cert:$credential");

            // ignore: avoid_print

            // This is the endpoint that will convert an authorization code obtained
            // via Sign in with Apple into a session in your system
            final signInWithAppleEndpoint = Uri(
              scheme: 'https',
              host: 'vgoapp.com',
              // port:8009,
              path: '/users/sign_in_with_apple',
              queryParameters: <String, String>{
                'code': credential.authorizationCode,
                if (credential.givenName != null)
                  'firstName': credential.givenName!,
                if (credential.familyName != null)
                  'lastName': credential.familyName!,
                'useBundleId':
                !kIsWeb || (Platform.isIOS || Platform.isMacOS)
                    ? 'true'
                    : 'false',
                if (credential.state != null) 'state': credential.state!,
              },
            );
            final response = await http.post(
              signInWithAppleEndpoint,
            );
            print(response);

            // If we got this far, a session based on the Apple ID credential has been created in your system,
            // and you can now set this as the app's session
            // ignore: avoid_print
            if (response.statusCode == 200) {
              var jsonData = jsonDecode(utf8.decode(response.bodyBytes));

              if(jsonData['error']=='null'){
                globalData.settingBox.put('login',true);
                globalData.settingBox.put('userId',jsonData['userId']);
                globalData.settingBox.put('teamId',jsonData['teamId']);
                globalData.settingBox.put('email',jsonData['email']);
                globalData.settingBox.put('fullname',jsonData['fullname']);
                globalData.settingBox.put('tokens',jsonData['tokens']);
                globalData.settingBox.put('tokensOfUse',jsonData['tokensOfUse']);
                return null;
              }else{
                return '用户已存在或服务器错误'.i18n;
              }
            } else {
              return null;
            }
            return null;
          },
        )
      ]:[],
      additionalSignupFields: [
        UserFormField(
          keyName: 'fullname',
          displayName: '您的姓名'.i18n,
          icon: const Icon(FontAwesomeIcons.userLarge),
        ),
      ],
      termsOfService: [
        TermOfService(
            id: 'termofuse',
            mandatory: true,
            text: '隐私条款'.i18n,
            linkUrl: 'https://wallebot.co/term.html',
            validationErrorMessage:"请同意我们的隐私条款".i18n
        ),
      ],
      onSubmitAnimationCompleted: () {
        Navigator.of(context).context.go('/');
      },
      onRecoverPassword: _recoverPassword,
      theme: LoginTheme(
          pageColorLight:Theme.of(context).primaryColor,
          pageColorDark:Theme.of(context).primaryColorDark,
          titleStyle:const TextStyle(fontSize: 28),
          authButtonPadding:const EdgeInsets.all(30),
      ),
      messages: LoginMessages(
          userHint: 'Email',
          passwordHint: '密码'.i18n,
          confirmPasswordHint: '请重复输入密码'.i18n,
          loginButton: '登录'.i18n,
          signupButton: '注册新用户'.i18n,
          forgotPasswordButton: '忘记密码?'.i18n,
          recoverPasswordButton: '帮助我'.i18n,
          goBackButton: '返回'.i18n,
          confirmPasswordError: '密码错误!'.i18n,
          recoverPasswordDescription:
          '请填写你的邮箱，我们会将重置链接发送至您邮箱'.i18n,
          recoverPasswordSuccess: '已发送重置连接到您的邮箱'.i18n,
          confirmSignupSuccess:'注册成功，欢迎您使用Walle!'.i18n
      ),
      children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  !kIsWeb && (Platform.isIOS || Platform.isMacOS)?'购买使用额度时，APP需用户注册邮箱等信息，否则无法充分提供内容服务。'.i18n:'',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Colors.white
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

  }
}
