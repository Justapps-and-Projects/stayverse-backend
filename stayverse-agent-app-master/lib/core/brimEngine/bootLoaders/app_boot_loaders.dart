import 'package:stayvers_agent/core/brimEngine/optional_startup.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:stayvers_agent/core/brimEngine/bootLoaders/brim_boot_loader.dart';
import 'package:stayvers_agent/core/config/appEnviroment/enviroment.dart';
import 'package:stayvers_agent/core/config/dependecies.dart';
import 'package:stayvers_agent/core/event/brim_resgister.dart';
import 'package:stayvers_agent/core/event/evenList/load_storage_to_cache.dart';
import 'package:stayvers_agent/core/service/storage/brim_storage.dart';
import 'package:stayvers_agent/core/service/streamChat/stream_client_service.dart';
import 'package:stayvers_agent/core/util/app/orientation.dart';
import 'package:stayvers_agent/core/util/app/platform_info.dart';
import 'package:stayvers_agent/core/util/map/map_utility.dart';

class AppBootLoaders extends BrimBootLoader {
  @override
  Future<void> boot() async {
    await BrimStorage.instance.initializeDataBase();

    await eventOn<LoadStorageToCache>();

    if (PlatformInfo.isAndroid) {
      await runOptionalStartupTask(
        FlutterDisplayMode.setHighRefreshRate,
        timeout: const Duration(milliseconds: 500),
      );
    }
    HandleDeviceOrientation.instance.setDeviceOrientation(Axis.vertical);

    MapUtility.instance.loadMapAssest();

    StreamClientService.instance.initClient(environment);

    // Backend availability must never gate the first frame or offline onboarding.
    unawaited(warmUpBackend());
  }

  @override
  Future<void> afterBoot() async {
    // Navigation runs from [SplashScreenPage] after the navigator is mounted.
  }
}
