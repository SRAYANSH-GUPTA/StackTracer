import '../entities/framework.dart';
import '../entities/framework_detection.dart';

class FrameworkDetector {
  const FrameworkDetector();

  FrameworkDetection detect(List<String> rawSignals) {
    final signals = rawSignals.toSet();
    final hasFlutter =
        signals.contains('libflutter.so') ||
        signals.contains('flutter_assets/');
    final hasReactNative =
        signals.contains('libreactnativejni.so') ||
        signals.contains('index.android.bundle');

    if (hasFlutter) {
      final confidence =
          signals.contains('libflutter.so') &&
              signals.contains('flutter_assets/')
          ? ConfidenceLevel.high
          : ConfidenceLevel.medium;
      return FrameworkDetection(
        framework: Framework.flutter,
        confidence: confidence,
        signals: rawSignals,
      );
    }

    if (hasReactNative) {
      final confidence =
          signals.contains('libreactnativejni.so') &&
              signals.contains('index.android.bundle')
          ? ConfidenceLevel.high
          : ConfidenceLevel.medium;
      return FrameworkDetection(
        framework: Framework.reactNative,
        confidence: confidence,
        signals: rawSignals,
      );
    }

    return FrameworkDetection(
      framework: signals.isEmpty ? Framework.native : Framework.unknown,
      confidence: signals.isEmpty
          ? ConfidenceLevel.low
          : ConfidenceLevel.medium,
      signals: rawSignals,
    );
  }
}
