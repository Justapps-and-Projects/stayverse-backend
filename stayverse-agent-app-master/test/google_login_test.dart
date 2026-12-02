import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stayvers_agent/core/service/socialAuth/google_login_service.dart';
import 'package:stayvers_agent/core/config/constant.dart';
import 'package:stayvers_agent/auth/model/dataSource/network/auth_network_respository.dart';

class _Google extends Mock implements GoogleSignIn {}

class _Account extends Mock implements GoogleSignInAccount {}

class _Tokens extends Mock implements GoogleSignInAuthentication {}

class _Adapter implements HttpClientAdapter {
  RequestOptions? request;
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream,
      Future<dynamic>? cancel) async {
    request = options;
    return ResponseBody.fromString(
        jsonEncode({
          'statusCode': 200,
          'message': 'OK',
          'data': {
            'access_token': 'synthetic-backend-session',
            'isEmailVerified': true,
            'user': {}
          }
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType]
        });
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('cancelled account chooser does not return credentials', () async {
    final google = _Google();
    when(() => google.signIn()).thenAnswer((_) async => null);
    expect(await GoogleLoginService(googleSignIn: google).getIdToken(), isNull);
  });
  test('native cancellation is silent', () async {
    final google = _Google();
    when(() => google.signIn())
        .thenThrow(PlatformException(code: 'sign_in_canceled'));
    expect(await GoogleLoginService(googleSignIn: google).getIdToken(), isNull);
  });
  test('missing Google ID token cannot authenticate', () async {
    final google = _Google();
    final account = _Account();
    when(() => google.signIn()).thenAnswer((_) async => account);
    final tokens = _Tokens();
    when(() => tokens.idToken).thenReturn(null);
    when(() => account.authentication).thenAnswer((_) async => tokens);
    await expectLater(GoogleLoginService(googleSignIn: google).getIdToken(),
        throwsStateError);
  });
  test('Google token is exchanged at the role-specific backend endpoint',
      () async {
    final google = _Google();
    final account = _Account();
    when(() => google.signIn()).thenAnswer((_) async => account);
    final tokens = _Tokens();
    when(() => tokens.idToken).thenReturn('synthetic-google-id-token');
    when(() => account.authentication).thenAnswer((_) async => tokens);
    final token = await GoogleLoginService(googleSignIn: google).getIdToken();
    final previous = Constant.host;
    Constant.host = 'https://api.example.invalid';
    addTearDown(() => Constant.host = previous);
    final adapter = _Adapter();
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    final result = await AuthNetworkRepository(dio: dio).socialLogin(token!);
    expect(result?.isSuccess, isTrue);
    expect(adapter.request?.path, '/agents/auth/social');
    expect(adapter.request?.data,
        {'provider': 'google', 'idToken': 'synthetic-google-id-token'});
  });
  test('blank ID tokens are rejected before a backend call', () async {
    final adapter = _Adapter();
    final dio = Dio()..httpClientAdapter = adapter;
    addTearDown(() => dio.close(force: true));
    await expectLater(
        AuthNetworkRepository(dio: dio).socialLogin(' '), throwsArgumentError);
    expect(adapter.request, isNull);
  });
}
