import 'package:flutter/material.dart';

import '../screens/scan_screen.dart';

class StackTracerApp extends StatelessWidget {
  const StackTracerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StackTracer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
        useMaterial3: true,
      ),
      home: const ScanScreen(),
    );
  }
}
