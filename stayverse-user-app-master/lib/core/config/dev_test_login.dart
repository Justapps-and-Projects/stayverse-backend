import 'package:flutter/foundation.dart';
import 'package:stayverse/core/config/appEnviroment/enviroment.dart';

/// Development form helpers. Enter test credentials locally; never embed account secrets.
bool get kDevTestLoginEnabled => kDebugMode && environment.isDev;

class DevTestUserCredentials {
  DevTestUserCredentials._();

  static const String email = '';
  static const String password = '';
}
