import 'package:flutter_mobile_feature_lab/models/feature_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FeatureSpec keeps version and platform metadata separated', () {
    const feature = FeatureSpec(
      id: 'camera',
      name: '카메라',
      category: 'Device',
      summary: '카메라 미리보기와 촬영을 시연합니다.',
      description: '기기 카메라를 초기화하고 이미지를 촬영합니다.',
      demoType: DemoType.camera,
      implementationStatus: ImplementationStatus.ready,
      plugin: PluginInfo(
        name: 'camera',
        packageUrl: 'https://pub.dev/packages/camera',
      ),
      versions: FeatureVersions(
        flutterSdk: VersionInfo(recommended: '검증 필요'),
        dartSdk: VersionInfo(recommended: '검증 필요'),
        plugin: VersionInfo(recommended: '검증 필요'),
        android: VersionInfo(introduced: 'SDK 24+'),
        ios: VersionInfo(introduced: 'iOS 13.0+'),
      ),
      platformSupport: PlatformSupport(
        android: PlatformSupportEntry(
          supported: true,
          minimumOs: 'Android SDK 24+',
          requiresPermission: true,
          setupNotes: ['AndroidManifest.xml에 카메라 권한을 선언합니다.'],
          limitations: ['기기별 CameraX 지원 차이가 있을 수 있습니다.'],
        ),
        ios: PlatformSupportEntry(
          supported: true,
          minimumOs: 'iOS 13.0+',
          requiresPermission: true,
          setupNotes: ['Info.plist에 NSCameraUsageDescription을 선언합니다.'],
          limitations: ['시뮬레이터에서는 실제 카메라 테스트가 제한됩니다.'],
        ),
      ),
      permissions: [
        PermissionInfo(
          name: 'Camera',
          android: 'android.permission.CAMERA',
          ios: 'NSCameraUsageDescription',
          reason: '카메라 미리보기와 촬영에 필요합니다.',
        ),
      ],
      docsLinks: [
        DocumentationLink(
          label: 'camera package',
          url: 'https://pub.dev/packages/camera',
          sourceType: DocumentationSourceType.pubDev,
        ),
      ],
    );

    expect(feature.versions.android.introduced, 'SDK 24+');
    expect(feature.platformSupport.android.supported, isTrue);
    expect(feature.docsLinks.single.sourceType, DocumentationSourceType.pubDev);
  });
}
