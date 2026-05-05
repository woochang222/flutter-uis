import '../models/feature_spec.dart';
import 'feature_repository.dart';

class LocalFeatureRepository extends FeatureRepository {
  @override
  List<FeatureSpec> getFeatures() => _features;
}

const _features = <FeatureSpec>[
  FeatureSpec(
    id: 'camera',
    name: '카메라',
    category: 'Device',
    summary: '카메라 미리보기와 촬영을 시연합니다.',
    description: '기기 카메라를 초기화하고 사진 촬영 결과를 화면에 표시합니다.',
    demoType: DemoType.camera,
    implementationStatus: ImplementationStatus.ready,
    plugin: PluginInfo(
      name: 'camera',
      packageUrl: 'https://pub.dev/packages/camera',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'pub.dev camera 요구사항 확인 필요'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(recommended: 'flutter pub add camera로 확인한 최신 호환 버전'),
      android: VersionInfo(introduced: 'Android SDK 24+'),
      ios: VersionInfo(introduced: 'iOS 13.0+'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: 'Android SDK 24+',
        requiresPermission: true,
        setupNotes: ['AndroidManifest.xml에 CAMERA 권한을 선언합니다.'],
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
  ),
  FeatureSpec(
    id: 'sensor',
    name: '센서',
    category: 'Device',
    summary: '가속도계 값을 실시간으로 표시합니다.',
    description: 'sensors_plus 스트림을 사용해 기기 움직임을 숫자와 인디케이터로 표시합니다.',
    demoType: DemoType.sensor,
    implementationStatus: ImplementationStatus.ready,
    plugin: PluginInfo(
      name: 'sensors_plus',
      packageUrl: 'https://pub.dev/packages/sensors_plus',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'Flutter 3.19.0+'),
      dartSdk: VersionInfo(recommended: 'Dart 3.3.0 이상, 4.0.0 미만'),
      plugin: VersionInfo(
        recommended: 'flutter pub add sensors_plus로 확인한 최신 호환 버전',
      ),
      android: VersionInfo(introduced: 'Android 지원'),
      ios: VersionInfo(introduced: 'iOS 12.0+'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: false,
        setupNotes: ['센서 미지원 기기에서는 스트림 오류를 처리합니다.'],
        limitations: ['Android 기기와 제조사에 따라 샘플링 주기가 달라질 수 있습니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: 'iOS 12.0+',
        requiresPermission: false,
        setupNotes: ['일부 모션 데이터 사용 시 NSMotionUsageDescription이 필요할 수 있습니다.'],
        limitations: ['센서 종류에 따라 실제 기기 테스트가 필요합니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Motion',
        android: '권한 선언 없음',
        ios: 'NSMotionUsageDescription',
        reason: '모션 데이터 사용 목적을 설명합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'sensors_plus package',
        url: 'https://pub.dev/packages/sensors_plus',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
  FeatureSpec(
    id: 'biometric',
    name: '생체 인증',
    category: 'Security',
    summary: 'OS 기본 생체 인증 프롬프트를 실행합니다.',
    description: '기기 지원 여부와 등록 상태를 확인한 뒤 로컬 인증을 실행합니다.',
    demoType: DemoType.biometric,
    implementationStatus: ImplementationStatus.ready,
    plugin: PluginInfo(
      name: 'local_auth',
      packageUrl: 'https://pub.dev/packages/local_auth',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'pub.dev local_auth 요구사항 확인 필요'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(
        recommended: 'flutter pub add local_auth로 확인한 최신 호환 버전',
      ),
      android: VersionInfo(introduced: 'Android SDK 24+'),
      ios: VersionInfo(introduced: 'iOS 13.0+'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: 'Android SDK 24+',
        requiresPermission: true,
        setupNotes: ['AndroidManifest.xml에 USE_BIOMETRIC 권한을 선언합니다.'],
        limitations: ['등록된 인증 수단이 없으면 인증을 실행할 수 없습니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: 'iOS 13.0+',
        requiresPermission: true,
        setupNotes: ['Info.plist에 NSFaceIDUsageDescription을 선언합니다.'],
        limitations: ['Face ID 또는 Touch ID 등록 상태에 따라 결과가 달라집니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Biometrics',
        android: 'android.permission.USE_BIOMETRIC',
        ios: 'NSFaceIDUsageDescription',
        reason: '생체 인증 프롬프트 실행에 필요합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'local_auth package',
        url: 'https://pub.dev/packages/local_auth',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
  FeatureSpec(
    id: 'location',
    name: '위치',
    category: 'Device',
    summary: '위치 권한과 현재 위치 조회를 다룰 예정입니다.',
    description: 'MVP 이후 구현할 예정 기능입니다.',
    demoType: DemoType.planned,
    implementationStatus: ImplementationStatus.planned,
    plugin: PluginInfo(
      name: 'geolocator',
      packageUrl: 'https://pub.dev/packages/geolocator',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: '구현 시 확인'),
      dartSdk: VersionInfo(recommended: '구현 시 확인'),
      plugin: VersionInfo(recommended: '구현 시 확인'),
      android: VersionInfo(recommended: '구현 시 확인'),
      ios: VersionInfo(recommended: '구현 시 확인'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '구현 시 확인',
        requiresPermission: true,
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: '구현 시 확인',
        requiresPermission: true,
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Location',
        android: 'ACCESS_FINE_LOCATION',
        ios: 'NSLocationWhenInUseUsageDescription',
        reason: '현재 위치 조회에 필요합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'geolocator package',
        url: 'https://pub.dev/packages/geolocator',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
];
