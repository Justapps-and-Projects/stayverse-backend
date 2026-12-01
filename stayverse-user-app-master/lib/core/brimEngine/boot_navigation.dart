import 'package:stayverse/core/config/dependecies.dart';
import 'package:stayverse/core/config/evn/env.dart';
import 'package:stayverse/core/service/storage/brim_storage.dart';
import 'package:stayverse/feature/splashScreen/view/page/onboarding.dart';

/// Resolves the post-splash destination from persisted session state.
String resolveBootRoute() {
  return BrimStorage.instance.read(Env.screenStorageScreen) ??
      OnboardingScreen.route;
}

/// Navigates away from splash once [MaterialApp] and the navigator are mounted.
void navigateFromSplash() {
  final route = resolveBootRoute();
  $navigate.clearAllTo(route);
}
