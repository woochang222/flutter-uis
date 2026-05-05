import 'package:flutter/material.dart';

import '../../data/feature_repository.dart';
import '../detail/feature_detail_screen.dart';
import 'feature_card.dart';

class FeatureCatalogScreen extends StatelessWidget {
  const FeatureCatalogScreen({required this.repository, super.key});

  final FeatureRepository repository;

  @override
  Widget build(BuildContext context) {
    final features = repository.getFeatures();

    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Feature Lab')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final feature = features[index];
          return FeatureCard(
            feature: feature,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FeatureDetailScreen(feature: feature),
                ),
              );
            },
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: features.length,
      ),
    );
  }
}
