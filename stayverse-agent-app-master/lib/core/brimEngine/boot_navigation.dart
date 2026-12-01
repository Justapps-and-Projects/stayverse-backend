import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/config/evn/env.dart';
import 'package:stayvers_agent/core/service/storage/brim_storage.dart';
import 'package:stayvers_agent/feature/splashScreen/view/page/onboarding.dart';

String resolveBootRoute() {
  return BrimStorage.instance.read(Env.screenStorageScreen) ??
      OnboardingScreen.route;
}

void navigateFromSplash() {
  final route = resolveBootRoute();
  $navigate.clearAllTo(route);
}
