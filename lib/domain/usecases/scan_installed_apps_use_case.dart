import '../entities/detected_app.dart';
import '../repositories/app_repository.dart';

class ScanInstalledAppsUseCase {
  const ScanInstalledAppsUseCase(this._repository);

  final AppRepository _repository;

  Future<List<DetectedApp>> call() {
    return _repository.scanInstalledApps();
  }
}
