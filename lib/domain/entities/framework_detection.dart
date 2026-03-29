import 'framework.dart';

class FrameworkDetection {
  const FrameworkDetection({
    required this.framework,
    required this.confidence,
    required this.signals,
  });

  final Framework framework;
  final ConfidenceLevel confidence;
  final List<String> signals;
}
