import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/detected_app.dart';
import '../../domain/entities/framework.dart';
import '../state/detection_notifier.dart';
import '../state/scan_state.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(detectionNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('StackTracer')),
      body: switch (state) {
        ScanIdle() => _EmptyState(
          onScan: () => ref.read(detectionNotifierProvider.notifier).scan(),
        ),
        ScanLoading() => const Center(child: CircularProgressIndicator()),
        ScanCompleted(:final apps) => _ResultsList(
          apps: apps,
          onRescan: () => ref.read(detectionNotifierProvider.notifier).scan(),
        ),
        ScanError(:final message) => _ErrorState(
          message: message,
          onRetry: () => ref.read(detectionNotifierProvider.notifier).scan(),
        ),
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Scan installed Android apps and detect Flutter or React Native packages.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onScan, child: const Text('Start scan')),
          ],
        ),
      ),
    );
  }
}

class _ResultsList extends StatelessWidget {
  const _ResultsList({required this.apps, required this.onRescan});

  final List<DetectedApp> apps;
  final VoidCallback onRescan;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${apps.length} apps scanned',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              TextButton(onPressed: onRescan, child: const Text('Rescan')),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: apps.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) => _AppTile(app: apps[index]),
          ),
        ),
      ],
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile({required this.app});

  final DetectedApp app;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: _AppIcon(icon: app.icon),
      title: Text(app.name),
      subtitle: Text(app.packageName),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_frameworkLabel(app.framework)),
          Text(
            app.confidence.name,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      isThreeLine: app.detectedSignals.isNotEmpty,
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      onTap: () => _showDetails(context, app),
    );
  }

  void _showDetails(BuildContext context, DetectedApp app) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(app.packageName),
            const SizedBox(height: 8),
            Text('Framework: ${_frameworkLabel(app.framework)}'),
            Text('Confidence: ${app.confidence.name}'),
            const SizedBox(height: 12),
            Text(
              app.detectedSignals.isEmpty
                  ? 'No framework signals found.'
                  : 'Signals: ${app.detectedSignals.join(', ')}',
            ),
            const SizedBox(height: 8),
            Text(
              'Source: ${app.installPath}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  String _frameworkLabel(Framework framework) {
    return switch (framework) {
      Framework.flutter => 'Flutter',
      Framework.reactNative => 'React Native',
      Framework.native => 'Native',
      Framework.unknown => 'Unknown',
    };
  }
}

class _AppIcon extends StatelessWidget {
  const _AppIcon({this.icon});

  final Uint8List? icon;

  @override
  Widget build(BuildContext context) {
    if (icon == null || icon!.isEmpty) {
      return const CircleAvatar(child: Icon(Icons.android));
    }

    return CircleAvatar(backgroundImage: MemoryImage(icon!));
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
