import 'dart:typed_data';

class RawScannedApp {
  const RawScannedApp({
    required this.name,
    required this.packageName,
    required this.installPath,
    required this.detectedSignals,
    this.icon,
  });

  final String name;
  final String packageName;
  final String installPath;
  final List<String> detectedSignals;
  final Uint8List? icon;

  factory RawScannedApp.fromMap(Map<Object?, Object?> map) {
    final rawIcon = map['icon'];
    return RawScannedApp(
      name: map['name'] as String? ?? 'Unknown',
      packageName: map['packageName'] as String? ?? '',
      installPath: map['installPath'] as String? ?? '',
      detectedSignals:
          (map['detectedSignals'] as List<Object?>? ?? const <Object?>[])
              .whereType<String>()
              .toList(),
      icon: rawIcon is Uint8List ? rawIcon : null,
    );
  }
}
