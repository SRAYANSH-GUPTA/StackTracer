import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/app/stack_tracer_app.dart';

void main() {
  runApp(const ProviderScope(child: StackTracerApp()));
}
