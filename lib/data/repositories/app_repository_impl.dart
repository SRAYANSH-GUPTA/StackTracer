import '../../domain/entities/detected_app.dart';
import '../../domain/repositories/app_repository.dart';
import '../../domain/services/framework_detector.dart';
import '../datasources/installed_apps_data_source.dart';

class AppRepositoryImpl implements AppRepository {
  const AppRepositoryImpl({
    required InstalledAppsDataSource dataSource,
    required FrameworkDetector frameworkDetector,
  }) : _dataSource = dataSource,
       _frameworkDetector = frameworkDetector;

  final InstalledAppsDataSource _dataSource;
  final FrameworkDetector _frameworkDetector;

  @override
  Future<List<DetectedApp>> scanInstalledApps() async {
    final rawApps = await _dataSource.scanInstalledApps();

    final apps = rawApps.map((app) {
      final detection = _frameworkDetector.detect(app.detectedSignals);
      return DetectedApp(
        name: app.name,
        packageName: app.packageName,
        installPath: app.installPath,
        framework: detection.framework,
        confidence: detection.confidence,
        detectedSignals: detection.signals,
        icon: app.icon,
      );
    }).toList();

    apps.sort((left, right) => left.name.compareTo(right.name));
    return apps;
  }
}
