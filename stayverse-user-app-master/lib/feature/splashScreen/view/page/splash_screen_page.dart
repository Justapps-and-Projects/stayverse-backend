import 'package:gif/gif.dart';

import 'package:stayverse/core/brimEngine/boot_navigation.dart';

import 'package:stayverse/core/commonLibs/common_libs.dart';

import 'package:stayverse/core/extension/extension.dart';

import 'package:stayverse/core/util/image/app_assets.dart';

import 'package:stayverse/shared/skeleton.dart';

class SplashScreenPage extends StatefulWidget {
  static const route = '/';

  const SplashScreenPage({super.key});

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage>
    with TickerProviderStateMixin {
  static const _minSplashDuration = Duration(milliseconds: 2800);

  late final GifController _gifController;

  @override
  void initState() {
    super.initState();

    _gifController = GifController(vsync: this);

    _playSplashAndNavigate();
  }

  Future<void> _playSplashAndNavigate() async {
    await Future<void>.delayed(_minSplashDuration);

    if (!mounted) return;

    navigateFromSplash();
  }

  @override
  void dispose() {
    _gifController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BrimSkeleton(
      backgroundColor: context.color.primary,
      body: Center(
        child: Gif(
          controller: _gifController,
          image: AssetImage(AppAsset.splashingGif),
          autostart: Autostart.loop,
          width: 0.45.sw,
          height: 0.45.sw,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
