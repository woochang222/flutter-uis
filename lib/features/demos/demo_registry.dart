import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';
import 'biometric_demo.dart';
import 'camera_demo.dart';
import 'location_demo.dart';
import 'media_picker_demo.dart';
import 'sensor_demo.dart';

class DemoRegistry extends StatelessWidget {
  const DemoRegistry({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return switch (feature.demoType) {
      DemoType.camera => const CameraDemo(),
      DemoType.sensor => const SensorDemo(),
      DemoType.biometric => const BiometricDemo(),
      DemoType.location => const LocationDemo(),
      DemoType.mediaPicker => const MediaPickerDemo(),
      DemoType.planned => const _DemoPlaceholder(
        title: '예정된 기능',
        message: '이 기능은 MVP 이후 구현됩니다.',
      ),
    };
  }
}

class _DemoPlaceholder extends StatelessWidget {
  const _DemoPlaceholder({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
      ),
    );
  }
}
