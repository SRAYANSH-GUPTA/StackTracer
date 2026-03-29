import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:stack_tracer/presentation/app/stack_tracer_app.dart';

void main() {
  testWidgets('renders StackTracer scan prompt', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyAppPlaceholder()));

    expect(find.text('StackTracer'), findsOneWidget);
    expect(find.text('Start scan'), findsOneWidget);
  });
}

class MyAppPlaceholder extends StatelessWidget {
  const MyAppPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const StackTracerApp();
  }
}
