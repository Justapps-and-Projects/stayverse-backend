class LoginResponse {
  final String? accessToken;
  final String? chatToken;
  final bool? isEmailVerified;
  final dynamic user;

  LoginResponse({
    this.chatToken,
    this.accessToken,
    this.isEmailVerified,
    this.user,
  });

  LoginResponse copyWith({
    String? chatToken,
    String? accessToken,
    bool? isEmailVerified,
    dynamic user,
  }) =>
      LoginResponse(
        chatToken: chatToken ?? this.chatToken,
        accessToken: accessToken ?? this.accessToken,
        isEmailVerified: isEmailVerified ?? this.isEmailVerified,
        user: user ?? this.user,
      );

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: json["access_token"]?.toString(),
        chatToken: json["chatToken"]?.toString(),
        isEmailVerified: _readBool(json["isEmailVerified"]),
        user: json["user"],
      );

  static bool? _readBool(dynamic v) {
    if (v == null) return null;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().trim().toLowerCase();
    if (s == 'true') return true;
    if (s == 'false') return false;
    return null;
  }

  Map<String, dynamic> toJson() => {
        "chatToken": chatToken,
        "access_token": accessToken,
        "isEmailVerified": isEmailVerified,
        "user": user,
      };
}
