import '../entities/detected_app.dart';

abstract class AppRepository {
  Future<List<DetectedApp>> scanInstalledApps();
}
