import 'package:dio/dio.dart';
import 'package:stayvers_agent/auth/model/data/login_request.dart';
import 'package:stayvers_agent/auth/model/data/register_request.dart';
import 'package:stayvers_agent/auth/model/data/reset_password.dart';
import 'package:stayvers_agent/auth/model/data/verify_request.dart';
import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/data/server_respond.dart';
import 'package:stayvers_agent/core/exception/app_exceptions.dart';
import 'package:stayvers_agent/core/util/app/logger.dart';

class _AuthPath {
  static String login = "/agents/login";
  static String register = "/agents/register";
  static String resetPassword = "/agents/forgot-password";
  static String forgetPassword = "/agents/request-forgot-password";
  static String verifyToken = "/agents/verify-token";
  static String sendToken = "/agents/send-token";
}

class AuthNetworkRepository {
  final log = BrimLogger.load("AuthRepository");

  AuthNetworkRepository({required this.dio});

  final Dio dio;

  ServerResponse? _parseResponse(dynamic data) {
    if (data == null) return null;
    if (data is Map<String, dynamic>) {
      return ServerResponse.fromJson(data);
    }
    if (data is Map) {
      return ServerResponse.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  Future<ServerResponse?> socialLogin(String idToken) async {
    if (idToken.trim().isEmpty) {
      throw ArgumentError('A Google ID token is required');
    }
    syncDioBaseUrl(dio);
    final result = await dio.post('/agents/auth/social',
        data: {'provider': 'google', 'idToken': idToken});
    return _parseResponse(result.data);
  }

  Future<ServerResponse?> login(LoginRequest loginRequest) async {
    syncDioBaseUrl(dio);
    const maxAttempts = 3;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final result = await dio.post(
          _AuthPath.login,
          data: loginRequest.toJson(),
        );
        return _parseResponse(result.data);
      } on DioException catch (e) {
        final canRetry =
            isRetryableNetworkError(e) && attempt < maxAttempts - 1;
        if (!canRetry) rethrow;
        await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
      }
    }

    return null;
  }

  Future<ServerResponse?> createAccount(
      RegisterUserRequest signupRequest) async {
    syncDioBaseUrl(dio);
    final result = await dio.post(
      _AuthPath.register,
      data: signupRequest.toJson(),
    );

    return _parseResponse(result.data);
  }

  Future<ServerResponse?> resetPassword(
      ResetPasswordRequest resetPasswordRequest) async {
    syncDioBaseUrl(dio);
    final result = await dio.post(
      _AuthPath.resetPassword,
      data: resetPasswordRequest.toJson(),
    );

    return _parseResponse(result.data);
  }

  Future<ServerResponse?> sendResetToken(String email) async {
    syncDioBaseUrl(dio);
    final encodedEmail = Uri.encodeComponent(email);
    final result = await dio.get("${_AuthPath.forgetPassword}/$encodedEmail");

    return _parseResponse(result.data);
  }

  Future<ServerResponse?> verifyToken(VeirfyTokenRequest veirfyRequest) async {
    syncDioBaseUrl(dio);
    final result = await dio.post(
      _AuthPath.verifyToken,
      data: veirfyRequest.toJson(),
    );

    return _parseResponse(result.data);
  }

  Future<ServerResponse?> sendToken(String email) async {
    syncDioBaseUrl(dio);
    final result = await dio.post(
      _AuthPath.sendToken,
      data: {'email': email},
    );

    return _parseResponse(result.data);
  }
}
