import 'package:stayvers_agent/auth/model/data/login_request.dart';

class VerificationCodeData {
  final String? email;
  final String? password;
  final String? initialOtp;

  VerificationCodeData({
    this.email,
    this.password,
    this.initialOtp,
  });

  LoginRequest toLoginRequest() =>
      LoginRequest(email: email, password: password);

  VerificationCodeData copyWith({
    String? email,
    String? password,
    String? initialOtp,
  }) =>
      VerificationCodeData(
        email: email ?? this.email,
        password: password ?? this.password,
        initialOtp: initialOtp ?? this.initialOtp,
      );

  factory VerificationCodeData.fromJson(Map<String, dynamic> json) =>
      VerificationCodeData(
        email: json["email"],
        password: json["password"],
        initialOtp: json["initialOtp"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "password": password,
        "initialOtp": initialOtp,
      };
}
