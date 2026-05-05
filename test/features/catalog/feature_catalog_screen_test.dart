import 'package:flutter/material.dart';
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/features/catalog/feature_catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('catalog renders feature cards with platform badges', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FeatureCatalogScreen(repository: LocalFeatureRepository()),
      ),
    );

    expect(find.text('Mobile Feature Lab'), findsOneWidget);
    expect(find.text('카메라'), findsOneWidget);
    expect(find.text('센서'), findsOneWidget);
    expect(find.text('생체 인증'), findsOneWidget);
    expect(find.text('Android'), findsWidgets);
    expect(find.text('iOS'), findsWidgets);
    expect(find.text('준비됨'), findsWidgets);
  });
}
