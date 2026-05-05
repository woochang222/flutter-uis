import 'package:flutter_mobile_feature_lab/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app starts on feature catalog', (tester) async {
    await tester.pumpWidget(const FeatureLabApp());

    expect(find.text('Mobile Feature Lab'), findsOneWidget);
    expect(find.text('카메라'), findsOneWidget);
  });
}
