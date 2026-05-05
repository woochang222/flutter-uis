import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/models/feature_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'LocalFeatureRepository exposes three ready demos and planned features',
    () {
      final repository = LocalFeatureRepository();
      final features = repository.getFeatures();

      expect(
        features.where(
          (item) => item.implementationStatus == ImplementationStatus.ready,
        ),
        hasLength(3),
      );
      expect(
        features.map((item) => item.id),
        containsAll(['camera', 'sensor', 'biometric']),
      );
      expect(features.every((item) => item.docsLinks.isNotEmpty), isTrue);
    },
  );

  test('findById returns matching feature or null', () {
    final repository = LocalFeatureRepository();

    expect(repository.findById('camera')?.demoType, DemoType.camera);
    expect(repository.findById('missing'), isNull);
  });
}
