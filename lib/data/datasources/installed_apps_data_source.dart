import 'dart:io';

import 'package:flutter/services.dart';

import '../models/raw_scanned_app.dart';

class InstalledAppsDataSource {
  const InstalledAppsDataSource();

  static const MethodChannel _channel = MethodChannel(
    'com.stacktracer/app_scanner',
  );

  Future<List<RawScannedApp>> scanInstalledApps() async {
    if (!Platform.isAndroid) {
      return const <RawScannedApp>[];
    }

    final response = await _channel.invokeMethod<List<Object?>>(
      'scanInstalledApps',
    );

    final items = response ?? const <Object?>[];
    return items
        .whereType<Map<Object?, Object?>>()
        .map(RawScannedApp.fromMap)
        .toList();
  }
}
