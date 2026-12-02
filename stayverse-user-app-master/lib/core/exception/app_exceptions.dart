import 'dart:io';

import 'package:dio/dio.dart';
import 'package:stayverse/core/data/server_respond.dart';
import 'package:stayverse/core/util/app/logger.dart';

///App exception exception handle custom exception from the server

final logger = BrimLogger.load("AppException");

class BrimAppException implements Exception {
  final String? message;

  BrimAppException([this.message]);

  @override
  String toString() {
    return message ?? 'An unknown error occurred';
  }

  /// Handle Dio error and throw App exception
  static Future<ServerResponse?> handleError(DioException e) async {
    if (e.response?.data != null && e.response!.data is Map<String, dynamic>) {
      try {
        return ServerResponse.fromJson(e.response!.data);
      } catch (_) {
        throw BrimAppException('Error occured please try again');
      }
    }

    if (e.response?.statusCode == 500) {
      throw BrimAppException(
          handleExceptionError(DioExceptionType.badResponse));
    }

    logger.e(
      'Dio error type=${e.type} message=${e.message} error=${e.error} '
      'status=${e.response?.statusCode}',
    );

    throw BrimAppException(handleExceptionError(e.type, error: e.error));
  }
}

class AuthException extends BrimAppException {
  AuthException([super.message]);
}

class UserNotFoundException extends BrimAppException {
  UserNotFoundException([super.message]);
}

class ErrorOtpException extends BrimAppException {
  ErrorOtpException([super.message]);
}

class FetchDataException extends BrimAppException {
  FetchDataException([super.message]);
}

class BadRequestException extends BrimAppException {
  // ignore: use_super_parameters
  BadRequestException([message]) : super(message);
}

class UnauthorisedException extends BrimAppException {
  // ignore: use_super_parameters
  UnauthorisedException([message]) : super(message);
}

class InvalidInputException extends BrimAppException {
  InvalidInputException([super.message]);
}

bool isRetryableNetworkError(DioException e) {
  if (e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.connectionError) {
    return true;
  }

  if (e.type != DioExceptionType.unknown) return false;

  final underlying = e.error;
  return underlying is SocketException ||
      underlying is HandshakeException ||
      underlying is TlsException ||
      underlying is HttpException;
}

String handleExceptionError(DioExceptionType errorType, {Object? error}) {
  if (error is ArgumentError) {
    return 'Unable to reach the server. Please restart the app and try again.';
  }

  if (error is SocketException || error is HttpException) {
    return 'Please check your internet connection.';
  }

  if (error is HandshakeException || error is TlsException) {
    return 'Secure connection failed. Please check your network and try again.';
  }

  switch (errorType) {
    case DioExceptionType.connectionTimeout:
      return "Please check your internet connection.";

    case DioExceptionType.sendTimeout:
      return "Stayed Long - Please check your network";

    case DioException.receiveTimeout:
      return "Stayed Long - Please check your network";

    case DioExceptionType.badCertificate:
      return "Please Try again";

    case DioException.badResponse:
      return "sorry its our fault, please try again later.";

    case DioExceptionType.cancel:
      return "please try again";

    case DioException.connectionError:
      return "Please check your internet connection.";

    case DioExceptionType.unknown:
      if (error != null) {
        return 'Connection failed (${error.runtimeType}). Please try again.';
      }
      return "Oops! Something went wrong, please try again later.";

    default:
      return "Error!!! We are working on it ";
  }
}
