import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';

class FeatureCard extends StatelessWidget {
  const FeatureCard({required this.feature, required this.onTap, super.key});

  final FeatureSpec feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusText = switch (feature.implementationStatus) {
      ImplementationStatus.ready => '준비됨',
      ImplementationStatus.planned => '예정',
      ImplementationStatus.unavailable => '사용 불가',
    };

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      feature.name,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  Chip(label: Text(statusText)),
                ],
              ),
              const SizedBox(height: 8),
              Text(feature.summary),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const Chip(label: Text('Android')),
                  const Chip(label: Text('iOS')),
                  Chip(label: Text(feature.category)),
                  Chip(label: Text(feature.plugin.name)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
