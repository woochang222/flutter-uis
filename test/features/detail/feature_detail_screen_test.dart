import 'package:flutter/material.dart';
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/features/detail/feature_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('detail renders demo area and four metadata tabs', (
    tester,
  ) async {
    final feature = LocalFeatureRepository().findById('camera')!;

    await tester.pumpWidget(
      MaterialApp(home: FeatureDetailScreen(feature: feature)),
    );

    expect(find.text('카메라'), findsWidgets);
    expect(find.text('데모'), findsOneWidget);
    expect(find.text('개요'), findsOneWidget);
    expect(find.text('버전'), findsOneWidget);
    expect(find.text('플랫폼'), findsOneWidget);
    expect(find.text('권한'), findsOneWidget);
  });
}
