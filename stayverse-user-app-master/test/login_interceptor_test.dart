import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stayverse/auth/model/data/login_request.dart';
import 'package:stayverse/auth/model/dataSource/network/auth_network_respository.dart';
import 'package:stayverse/core/config/constant.dart';
import 'package:stayverse/core/interceptor/content_type_interceptor.dart';

class _AuthAdapter implements HttpClientAdapter {
  _AuthAdapter(this.status);
  final int status;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<dynamic>? cancelFuture) async {
    request = options;
    return ResponseBody.fromString(jsonEncode({
      'statusCode': status,
      'message': status == 200 ? 'Request successful' : 'Invalid credentials',
      'data': status == 200 ? {'access_token': 'synthetic-test-token'} : null,
      'error': null,
    }), status, headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late String originalHost;
  setUp(() { originalHost = Constant.host; Constant.host = 'https://api.example.invalid'; });
  tearDown(() { Constant.host = originalHost; });

  test('login uses the backend contract and preserves password bytes', () async {
    final adapter = _AuthAdapter(200);
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    dio.interceptors.add(ContentTypeInterceptor());
    final response = await AuthNetworkRepository(dio: dio).login(
      LoginRequest(email: 'synthetic@example.invalid', password: ' synthetic-password '),
    );
    expect(response?.isSuccess, isTrue);
    expect(adapter.request?.path, '/users/login');
    expect(adapter.request?.data['password'], ' synthetic-password ');
    expect(adapter.request?.headers[Headers.contentTypeHeader], Headers.jsonContentType);
  });

  test('invalid credentials propagate as 401 without retrying authentication', () async {
    final dio = Dio()..httpClientAdapter = _AuthAdapter(401);
    addTearDown(() => dio.close(force: true));
    await expectLater(
      AuthNetworkRepository(dio: dio).login(LoginRequest(email: 'synthetic@example.invalid', password: 'invalid-test-password')),
      throwsA(isA<DioException>().having((e) => e.response?.statusCode, 'status', 401)),
    );
  });
}
