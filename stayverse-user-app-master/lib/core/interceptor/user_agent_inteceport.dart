import 'dart:io';



import 'package:dio/dio.dart';

import 'package:stayverse/core/config/dependecies.dart';

import 'package:stayverse/core/config/deviceInfo/app_device_information.dart';

import 'package:stayverse/core/util/app/logger.dart';



/// [UserAgentInterceptor] intercepts requests and can add user-specific headers.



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

    return 'Stayverse/$version ($os; $model)';

  }



  String _asciiOnly(String value) {

    return value.replaceAll(RegExp(r'[^\x20-\x7E]'), '').trim();

  }

}
