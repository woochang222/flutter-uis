import 'package:flutter/material.dart';
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/features/detail/feature_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('detail renders demo area and four metadata tabs', (
    tester,
  ) async {
    final feature = LocalFeatureRepository().findById('location')!;

    await tester.pumpWidget(
      MaterialApp(home: FeatureDetailScreen(feature: feature)),
    );

    expect(find.text('위치'), findsWidgets);
    expect(find.text('데모'), findsOneWidget);
    expect(find.text('개요'), findsOneWidget);
    expect(find.text('버전'), findsOneWidget);
    expect(find.text('플랫폼'), findsOneWidget);
    expect(find.text('권한'), findsOneWidget);
  });

  testWidgets('detail tabs show metadata without overflow on compact screens', (
    tester,
  ) async {
    final feature = LocalFeatureRepository().findById('location')!;
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.4)),
        child: MaterialApp(home: FeatureDetailScreen(feature: feature)),
      ),
    );

    expect(find.byType(TabBarView), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pump();

    await tester.drag(find.byType(TabBarView), const Offset(-400, 0));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Flutter SDK'), findsOneWidget);

    await tester.drag(find.byType(TabBarView), const Offset(-400, 0));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Android'), findsWidgets);

    await tester.drag(find.byType(TabBarView), const Offset(-400, 0));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Location'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
