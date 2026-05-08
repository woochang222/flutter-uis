import 'package:flutter/material.dart';
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/features/demos/demo_registry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('registry renders location demo', (tester) async {
    final feature = LocalFeatureRepository().findById('location')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    expect(find.text('위치 데모'), findsOneWidget);
    expect(find.text('현재 위치 조회'), findsOneWidget);
  });

  testWidgets('registry renders media picker demo', (tester) async {
    final feature = LocalFeatureRepository().findById('media-picker')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    expect(find.text('미디어 선택 데모'), findsOneWidget);
    expect(find.text('이미지 선택'), findsOneWidget);
  });

  testWidgets('registry renders share sheet demo', (tester) async {
    final feature = LocalFeatureRepository().findById('share-sheet')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    expect(find.text('공유 시트 데모'), findsOneWidget);
    expect(find.text('공유 시트 열기'), findsOneWidget);
  });

  testWidgets('registry renders webview demo', (tester) async {
    final feature = LocalFeatureRepository().findById('webview')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    expect(find.text('웹뷰 데모'), findsOneWidget);
    expect(
      find.text('https://todolist-frontend-liard.vercel.app'),
      findsAtLeastNWidgets(1),
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('데스크톱 모드'), findsOneWidget);
    expect(find.textContaining('1024 x 768'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(find.text('새로고침'), findsOneWidget);
  });

  testWidgets('webview URL field can be edited', (tester) async {
    final feature = LocalFeatureRepository().findById('webview')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    await tester.enterText(find.byType(TextField), 'https://example.com');

    expect(find.text('https://example.com'), findsOneWidget);
  });

  testWidgets('registry renders planned release copy', (tester) async {
    final feature = LocalFeatureRepository().findById('deep-link')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    expect(find.text('이후 업데이트 예정'), findsOneWidget);
    expect(find.textContaining('아직 실행 데모는 제공하지 않습니다'), findsOneWidget);
  });
}
