import 'package:flutter_line_sdk/flutter_line_sdk.dart';

Future<LoginResult> loginLine() async {
  final loginOption = LoginOption(false, 'normal');

  return await LineSDK.instance.login(
    scopes: ["profile", "openid", "email"],
    option: loginOption,
  );
}

Future<void> logoutLine() => LineSDK.instance.logout();
