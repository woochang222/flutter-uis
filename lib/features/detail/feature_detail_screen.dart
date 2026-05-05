import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';

class FeatureDetailScreen extends StatelessWidget {
  const FeatureDetailScreen({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(feature.name)),
      body: Center(child: Text(feature.description)),
    );
  }
}
