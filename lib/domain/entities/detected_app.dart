import 'dart:typed_data';

import 'framework.dart';

class DetectedApp {
  const DetectedApp({
    required this.name,
    required this.packageName,
    required this.installPath,
    required this.framework,
    required this.confidence,
    required this.detectedSignals,
    this.icon,
  });

  final String name;
  final String packageName;
  final String installPath;
  final Framework framework;
  final ConfidenceLevel confidence;
  final List<String> detectedSignals;
  final Uint8List? icon;
}
