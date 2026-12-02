import 'dart:io';

import 'package:dio/dio.dart';
import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/config/deviceInfo/app_device_information.dart';
import 'package:stayvers_agent/core/util/app/logger.dart';

class UserAgentInterceptor extends InterceptorsWrapper {
  UserAgentInterceptor();
  final log = BrimLogger.load(UserAgentInterceptor);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final device = locator.get<BrimDeviceInfo>();
    final info = device.deviceInformation;
    if (info != null) {
      options.headers[HttpHeaders.userAgentHeader] = _safeUserAgent(info);
    }

    handler.next(options);
  }

  String _safeUserAgent(DeviceInformation info) {
    final version = _asciiOnly(info.appVersion);
    final os = _asciiOnly(info.os);
    final model = _asciiOnly(info.model ?? 'device');
    return 'StayverseAgent/$version ($os; $model)';
  }

  String _asciiOnly(String value) {
    return value.replaceAll(RegExp(r'[^\x20-\x7E]'), '').trim();
  }
}
