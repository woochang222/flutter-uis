import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/models/feature_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'LocalFeatureRepository exposes ready demos and planned release features',
    () {
      final repository = LocalFeatureRepository();
      final features = repository.getFeatures();
      final readyFeatures = features
          .where(
            (item) => item.implementationStatus == ImplementationStatus.ready,
          )
          .map((item) => item.id);
      final plannedFeatures = features
          .where(
            (item) => item.implementationStatus == ImplementationStatus.planned,
          )
          .map((item) => item.id);

      expect(
        readyFeatures,
        containsAll([
          'camera',
          'sensor',
          'biometric',
          'location',
          'media-picker',
          'share-sheet',
          'webview',
        ]),
      );
      expect(readyFeatures, hasLength(7));
      expect(
        plannedFeatures,
        containsAll([
          'push-notification',
          'deep-link',
          'platform-channel',
          'background-task',
          'in-app-purchase',
          'file-download',
          'nfc',
          'bluetooth',
          'app-settings',
          'map',
          'qr-barcode-scan',
        ]),
      );
      expect(features.every((item) => item.docsLinks.isNotEmpty), isTrue);
    },
  );

  test(
    'all ready mobile demos have platform, permission, and version metadata',
    () {
      final repository = LocalFeatureRepository();
      final readyFeatures = repository.getFeatures().where(
        (item) => item.implementationStatus == ImplementationStatus.ready,
      );

      for (final feature in readyFeatures) {
        expect(feature.platformSupport.android.minimumOs, isNotEmpty);
        expect(feature.platformSupport.ios.minimumOs, isNotEmpty);
        expect(feature.permissions, isNotEmpty);
        expect(feature.versions.flutterSdk.recommended, isNotEmpty);
        expect(feature.versions.dartSdk.recommended, isNotEmpty);
        expect(feature.versions.plugin.recommended, isNotEmpty);
      }
    },
  );

  test('findById returns matching feature or null', () {
    final repository = LocalFeatureRepository();

    expect(repository.findById('camera')?.demoType, DemoType.camera);
    expect(repository.findById('location')?.demoType, DemoType.location);
    expect(repository.findById('media-picker')?.demoType, DemoType.mediaPicker);
    expect(repository.findById('share-sheet')?.demoType, DemoType.shareSheet);
    expect(repository.findById('webview')?.demoType, DemoType.webView);
    expect(repository.findById('missing'), isNull);
  });
}
