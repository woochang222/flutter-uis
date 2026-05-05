import 'package:flutter/material.dart';

import 'data/local_feature_repository.dart';
import 'features/catalog/feature_catalog_screen.dart';

void main() {
  runApp(const FeatureLabApp());
}

class FeatureLabApp extends StatelessWidget {
  const FeatureLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Feature Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
      ),
      home: FeatureCatalogScreen(repository: LocalFeatureRepository()),
    );
  }
}
