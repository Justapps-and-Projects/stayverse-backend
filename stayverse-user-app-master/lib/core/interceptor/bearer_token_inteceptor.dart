// ignore_for_file: unused_element

import 'dart:io';

import 'package:dio/dio.dart';
import 'package:stayverse/core/service/brimAuth/brim_auth.dart';
import 'package:stayverse/core/util/app/logger.dart';

///[BearerTokenInterceptor] intercept call you can add user key here

class BearerTokenInterceptor extends InterceptorsWrapper {
  BearerTokenInterceptor();
  final log = BrimLogger.load(BearerTokenInterceptor);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = BrimAuth.token();

    if (token != null && token.trim().isNotEmpty) {
      options.headers[HttpHeaders.authorizationHeader] = 'Bearer $token';
    }

    handler.next(options);
  }
}
