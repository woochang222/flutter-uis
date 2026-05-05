import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';

class DemoRegistry extends StatelessWidget {
  const DemoRegistry({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return switch (feature.demoType) {
      DemoType.camera => const _DemoPlaceholder(
        title: '카메라 데모',
        message: '카메라 미리보기와 촬영 기능을 실행합니다.',
      ),
      DemoType.sensor => const _DemoPlaceholder(
        title: '센서 데모',
        message: '가속도계 값을 실시간으로 표시합니다.',
      ),
      DemoType.biometric => const _DemoPlaceholder(
        title: '생체 인증 데모',
        message: 'OS 인증 프롬프트를 실행합니다.',
      ),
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
