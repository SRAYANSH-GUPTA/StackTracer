import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/installed_apps_data_source.dart';
import '../../data/repositories/app_repository_impl.dart';
import '../../domain/repositories/app_repository.dart';
import '../../domain/services/framework_detector.dart';
import '../../domain/usecases/scan_installed_apps_use_case.dart';
import 'scan_state.dart';

final installedAppsDataSourceProvider = Provider<InstalledAppsDataSource>(
  (ref) => const InstalledAppsDataSource(),
);

final frameworkDetectorProvider = Provider<FrameworkDetector>(
  (ref) => const FrameworkDetector(),
);

final appRepositoryProvider = Provider<AppRepository>(
  (ref) => AppRepositoryImpl(
    dataSource: ref.watch(installedAppsDataSourceProvider),
    frameworkDetector: ref.watch(frameworkDetectorProvider),
  ),
);

final scanInstalledAppsUseCaseProvider = Provider<ScanInstalledAppsUseCase>(
  (ref) => ScanInstalledAppsUseCase(ref.watch(appRepositoryProvider)),
);

final detectionNotifierProvider =
    StateNotifierProvider<DetectionNotifier, ScanState>(
      (ref) => DetectionNotifier(ref.watch(scanInstalledAppsUseCaseProvider)),
    );

class DetectionNotifier extends StateNotifier<ScanState> {
  DetectionNotifier(this._scanInstalledAppsUseCase) : super(const ScanIdle());

  final ScanInstalledAppsUseCase _scanInstalledAppsUseCase;

  Future<void> scan() async {
    state = const ScanLoading();

    try {
      final apps = await _scanInstalledAppsUseCase();
      state = ScanCompleted(apps);
    } catch (error) {
      state = ScanError(error.toString());
    }
  }
}
