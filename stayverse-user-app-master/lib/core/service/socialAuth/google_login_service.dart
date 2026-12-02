import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

// Existing StayVerse web OAuth client. Public identifier, not a client secret.
const googleServerClientId =
    '576811326554-t11hkabu4d5oog1vf8ce8renubj219qn.apps.googleusercontent.com';

class GoogleLoginService {
  GoogleLoginService({GoogleSignIn? googleSignIn})
      : _google = googleSignIn ??
            GoogleSignIn(
              scopes: const ['email', 'profile'],
              serverClientId: googleServerClientId,
            );

  static final instance = GoogleLoginService();
  final GoogleSignIn _google;

  /// Null means the account chooser was cancelled. Never send a blank token.
  Future<String?> getIdToken() async {
    try {
      final account = await _google.signIn();
      if (account == null) return null;
      final token = (await account.authentication).idToken?.trim();
      if (token == null || token.isEmpty) {
        throw StateError(
            'Google did not return a sign-in token. Please try again.');
      }
      return token;
    } on PlatformException catch (error) {
      if (error.code == 'sign_in_canceled') return null;
      if (error.code == 'network_error') {
        throw StateError(
            'Google sign-in needs an internet connection. Please try again.');
      }
      throw StateError(
          'Google sign-in is unavailable. Please try again or sign in with your email.');
    }
  }
}
