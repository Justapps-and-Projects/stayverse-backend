// ignore_for_file: unused_element

import 'package:dio/dio.dart';
import 'package:stayvers_agent/core/util/app/logger.dart';

class ContentTypeInterceptor extends InterceptorsWrapper {
  ContentTypeInterceptor();
  final log = BrimLogger.load(ContentTypeInterceptor);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Dio must generate the multipart header (including its boundary) for
    // FormData. Supplying a bare "multipart/form-data" header makes multer
    // reject the upload before the apartment can be persisted.
    if (options.data is! FormData) {
      options.headers[Headers.contentTypeHeader] = Headers.jsonContentType;
    }

    handler.next(options);
  }
}
