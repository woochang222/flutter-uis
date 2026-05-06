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
    summary: '위치 권한과 현재 좌표 조회를 시연합니다.',
    description: '위치 서비스와 권한 상태를 확인한 뒤 현재 위도, 경도, 정확도를 표시합니다.',
    demoType: DemoType.location,
    implementationStatus: ImplementationStatus.ready,
    plugin: PluginInfo(
      name: 'geolocator',
      packageUrl: 'https://pub.dev/packages/geolocator',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'pub.dev geolocator 요구사항 확인 필요'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(
        recommended: 'flutter pub add geolocator로 확인한 최신 호환 버전',
      ),
      android: VersionInfo(introduced: 'Android 지원'),
      ios: VersionInfo(introduced: 'iOS 지원'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['AndroidManifest.xml에 위치 권한을 선언합니다.'],
        limitations: ['위치 서비스가 꺼져 있으면 현재 위치를 조회할 수 없습니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['Info.plist에 NSLocationWhenInUseUsageDescription을 선언합니다.'],
        limitations: ['시뮬레이터 위치는 가상 위치 설정에 의존합니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Location',
        android: 'android.permission.ACCESS_FINE_LOCATION',
        ios: 'NSLocationWhenInUseUsageDescription',
        reason: '현재 위치 좌표 조회에 필요합니다.',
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
  FeatureSpec(
    id: 'media-picker',
    name: '미디어 선택',
    category: 'Media',
    summary: 'OS 기본 이미지 선택 흐름을 실행합니다.',
    description: 'image_picker로 갤러리 이미지를 선택하고 선택 결과를 화면에 요약합니다.',
    demoType: DemoType.mediaPicker,
    implementationStatus: ImplementationStatus.ready,
    plugin: PluginInfo(
      name: 'image_picker',
      packageUrl: 'https://pub.dev/packages/image_picker',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'pub.dev image_picker 요구사항 확인 필요'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(
        recommended: 'flutter pub add image_picker로 확인한 최신 호환 버전',
      ),
      android: VersionInfo(introduced: 'Android 지원'),
      ios: VersionInfo(introduced: 'iOS 지원'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['Android 버전에 따라 시스템 Photo Picker 또는 저장소 접근 정책을 따릅니다.'],
        limitations: ['사용자가 선택을 취소하면 파일 경로가 반환되지 않습니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['Info.plist에 NSPhotoLibraryUsageDescription을 선언합니다.'],
        limitations: ['제한된 사진 접근 권한에서는 사용자가 허용한 항목만 선택할 수 있습니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Photos',
        android: 'Android Photo Picker 또는 저장소/미디어 접근 정책',
        ios: 'NSPhotoLibraryUsageDescription',
        reason: '갤러리에서 이미지를 선택하는 데 필요합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'image_picker package',
        url: 'https://pub.dev/packages/image_picker',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
  FeatureSpec(
    id: 'share-sheet',
    name: '공유 시트',
    category: 'System UI',
    summary: 'OS 기본 공유 시트를 호출합니다.',
    description: 'share_plus로 샘플 텍스트를 Android/iOS 공유 시트에 전달합니다.',
    demoType: DemoType.shareSheet,
    implementationStatus: ImplementationStatus.ready,
    plugin: PluginInfo(
      name: 'share_plus',
      packageUrl: 'https://pub.dev/packages/share_plus',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'pub.dev share_plus 요구사항 확인 필요'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(
        recommended: 'flutter pub add share_plus로 확인한 최신 호환 버전',
      ),
      android: VersionInfo(introduced: 'Android 지원'),
      ios: VersionInfo(introduced: 'iOS 지원'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: false,
        setupNotes: ['공유 대상 앱 설치 상태에 따라 표시되는 항목이 달라집니다.'],
        limitations: ['에뮬레이터에는 공유 대상 앱이 부족할 수 있습니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: false,
        setupNotes: ['iPad에서는 공유 시트 위치 기준 Rect가 필요할 수 있습니다.'],
        limitations: ['시뮬레이터의 공유 대상은 실제 기기보다 제한적입니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Share',
        android: '권한 선언 없음',
        ios: '권한 선언 없음',
        reason: 'OS 공유 시트 호출 자체에는 별도 권한이 필요하지 않습니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'share_plus package',
        url: 'https://pub.dev/packages/share_plus',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
  FeatureSpec(
    id: 'push-notification',
    name: '푸시 알림',
    category: 'Messaging',
    summary: '푸시 알림 권한과 수신 흐름을 이후 업데이트에 추가할 예정입니다.',
    description: 'Firebase Cloud Messaging 기반 푸시 알림 설정과 테스트 발송 흐름을 다룰 예정입니다.',
    demoType: DemoType.planned,
    implementationStatus: ImplementationStatus.planned,
    plugin: PluginInfo(
      name: 'firebase_messaging',
      packageUrl: 'https://pub.dev/packages/firebase_messaging',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: '구현 시 pub.dev 요구사항 확인'),
      dartSdk: VersionInfo(recommended: '구현 시 현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(recommended: '구현 시 최신 호환 버전 확인'),
      android: VersionInfo(recommended: 'Android 13+ 알림 권한 정책 확인'),
      ios: VersionInfo(recommended: 'APNs와 iOS 알림 권한 정책 확인'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['Firebase 프로젝트와 google-services 설정이 필요합니다.'],
        limitations: ['외부 Firebase/APNs 설정 없이는 실제 수신 테스트가 제한됩니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['APNs 인증서 또는 키와 iOS 알림 권한 설명이 필요합니다.'],
        limitations: ['시뮬레이터와 개발 프로비저닝 상태에 따라 동작이 달라집니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Notifications',
        android: 'android.permission.POST_NOTIFICATIONS',
        ios: 'UserNotifications authorization',
        reason: '푸시 알림 표시와 권한 요청에 필요합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'firebase_messaging package',
        url: 'https://pub.dev/packages/firebase_messaging',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
  FeatureSpec(
    id: 'deep-link',
    name: '딥링크',
    category: 'Navigation',
    summary: '외부 링크로 앱의 특정 화면을 여는 흐름을 이후 업데이트에 추가할 예정입니다.',
    description: 'Android App Links와 iOS Universal Links 설정, Flutter 라우팅 연결을 다룰 예정입니다.',
    demoType: DemoType.planned,
    implementationStatus: ImplementationStatus.planned,
    plugin: PluginInfo(
      name: 'Flutter deep linking',
      packageUrl: 'https://docs.flutter.dev/ui/navigation/deep-linking',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: '구현 시 Flutter deep linking 문서 확인'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(recommended: '플러그인 없이 Flutter 라우팅으로 구현 가능'),
      android: VersionInfo(recommended: 'Android App Links 지원 정책 확인'),
      ios: VersionInfo(recommended: 'iOS Universal Links 지원 정책 확인'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: 'Android 지원',
        requiresPermission: false,
        setupNotes: ['AndroidManifest.xml에 intent-filter와 도메인 검증 설정이 필요합니다.'],
        limitations: ['도메인 assetlinks.json 설정 없이는 검증된 앱 링크 테스트가 제한됩니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: 'iOS 지원',
        requiresPermission: false,
        setupNotes: ['Associated Domains와 apple-app-site-association 설정이 필요합니다.'],
        limitations: ['실제 도메인과 프로비저닝 설정이 필요합니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Deep Link',
        android: '권한 선언 없음',
        ios: '권한 선언 없음',
        reason: '딥링크 자체에는 별도 런타임 권한이 필요하지 않습니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'Flutter deep linking',
        url: 'https://docs.flutter.dev/ui/navigation/deep-linking',
        sourceType: DocumentationSourceType.flutter,
      ),
    ],
  ),
  FeatureSpec(
    id: 'platform-channel',
    name: '플랫폼 채널',
    category: 'Native Bridge',
    summary: 'Flutter와 네이티브 코드 간 메시지 교환을 이후 업데이트에 추가할 예정입니다.',
    description: 'MethodChannel로 Android Kotlin과 iOS Swift 네이티브 API를 호출하는 예제를 다룰 예정입니다.',
    demoType: DemoType.planned,
    implementationStatus: ImplementationStatus.planned,
    plugin: PluginInfo(
      name: 'Platform channels',
      packageUrl: 'https://docs.flutter.dev/platform-integration/platform-channels',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: '구현 시 Flutter platform channels 문서 확인'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(recommended: '플러그인 없이 Flutter SDK API로 구현 가능'),
      android: VersionInfo(recommended: 'Kotlin 기반 Android embedding 확인'),
      ios: VersionInfo(recommended: 'Swift 기반 iOS Runner 설정 확인'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: 'Android 지원',
        requiresPermission: false,
        setupNotes: ['MainActivity에 MethodChannel 핸들러를 연결합니다.'],
        limitations: ['네이티브 API별 권한과 스레딩 제약을 별도로 처리해야 합니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: 'iOS 지원',
        requiresPermission: false,
        setupNotes: ['AppDelegate 또는 SceneDelegate에 FlutterMethodChannel을 연결합니다.'],
        limitations: ['네이티브 API별 권한과 메인 스레드 제약을 별도로 처리해야 합니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Native API',
        android: '사용하는 네이티브 API에 따라 다름',
        ios: '사용하는 네이티브 API에 따라 다름',
        reason: '플랫폼 채널 자체보다 호출 대상 네이티브 API의 권한이 중요합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'Flutter platform channels',
        url: 'https://docs.flutter.dev/platform-integration/platform-channels',
        sourceType: DocumentationSourceType.flutter,
      ),
    ],
  ),
  FeatureSpec(
    id: 'background-task',
    name: '백그라운드 작업',
    category: 'System',
    summary: '주기적 백그라운드 실행 흐름을 이후 업데이트에 추가할 예정입니다.',
    description: 'workmanager 기반으로 백그라운드 작업 등록과 실행 상태 확인을 다룰 예정입니다.',
    demoType: DemoType.planned,
    implementationStatus: ImplementationStatus.planned,
    plugin: PluginInfo(
      name: 'workmanager',
      packageUrl: 'https://pub.dev/packages/workmanager',
    ),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: '구현 시 pub.dev workmanager 요구사항 확인'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(recommended: '구현 시 최신 호환 버전 확인'),
      android: VersionInfo(recommended: 'WorkManager 지원 정책 확인'),
      ios: VersionInfo(recommended: 'BGTaskScheduler 지원 정책 확인'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: false,
        setupNotes: ['Android WorkManager 제약 조건과 초기화 코드를 설정합니다.'],
        limitations: ['배터리 최적화와 제조사 정책에 따라 실행 시점이 달라집니다.'],
      ),
      ios: PlatformSupportEntry(
        supported: true,
        minimumOs: '패키지 요구사항 기준',
        requiresPermission: true,
        setupNotes: ['BGTaskScheduler 식별자와 백그라운드 모드를 설정합니다.'],
        limitations: ['iOS는 백그라운드 실행 시간을 강하게 제한합니다.'],
      ),
    ),
    permissions: [
      PermissionInfo(
        name: 'Background Execution',
        android: '권한 선언 없음',
        ios: 'Background Modes capability',
        reason: '백그라운드 실행 등록과 플랫폼 capability 설정에 필요합니다.',
      ),
    ],
    docsLinks: [
      DocumentationLink(
        label: 'workmanager package',
        url: 'https://pub.dev/packages/workmanager',
        sourceType: DocumentationSourceType.pubDev,
      ),
    ],
  ),
];
