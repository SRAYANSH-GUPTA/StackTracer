import '../../domain/entities/detected_app.dart';

sealed class ScanState {
  const ScanState();
}

class ScanIdle extends ScanState {
  const ScanIdle();
}

class ScanLoading extends ScanState {
  const ScanLoading();
}

class ScanCompleted extends ScanState {
  const ScanCompleted(this.apps);

  final List<DetectedApp> apps;
}

class ScanError extends ScanState {
  const ScanError(this.message);

  final String message;
}
