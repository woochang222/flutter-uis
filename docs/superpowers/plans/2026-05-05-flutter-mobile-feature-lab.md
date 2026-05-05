# Flutter Mobile Feature Lab Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 모바일 전용 Flutter 기능 랩 앱을 만들고, 기능 카드 카탈로그와 카메라/센서/생체 인증 데모의 확장 가능한 기반을 구현한다.

**Architecture:** 앱은 기능 메타데이터, 카탈로그/상세 UI, 네이티브 데모 실행을 분리한다. 첫 구현은 로컬 데이터 저장소를 사용하지만, 저장소 인터페이스를 통해 나중에 원격 JSON 소스로 바꿀 수 있게 한다.

**Tech Stack:** Flutter, Dart, Material 3, `camera`, `sensors_plus`, `local_auth`, `flutter_test`.

---

## 구현 전 준비

현재 디렉터리 `C:\Users\nanen\Projects\flutter-uis`는 비어 있고 Git 저장소가 아니다. 구현 시작 전에 Flutter SDK가 설치되어 있어야 한다.

공식 문서 확인 기준:

- `camera`: https://pub.dev/packages/camera
- `sensors_plus`: https://pub.dev/packages/sensors_plus
- `local_auth`: https://pub.dev/packages/local_auth
- Flutter testing: https://docs.flutter.dev/testing

계획 작성 시점에 pub.dev에서 확인한 정보:

- `camera`는 Android SDK 24+, iOS 13.0+ 지원으로 표시된다.
- `sensors_plus`는 Flutter 3.19.0+, Dart 3.3.0 이상, iOS 12.0+ 요구사항으로 표시된다.
- `local_auth`는 Android SDK 24+, iOS 13.0+ 지원으로 표시된다.

구현자는 실제 코드 작성 직전에 `flutter pub add` 또는 pub.dev 페이지에서 최신 버전을 다시 확인한다.

## 파일 구조

생성 또는 수정할 주요 파일:

- Create: `pubspec.yaml` - Flutter 프로젝트 의존성 선언
- Create: `lib/main.dart` - 앱 진입점과 테마
- Create: `lib/models/feature_spec.dart` - 기능 메타데이터 모델
- Create: `lib/data/feature_repository.dart` - 기능 저장소 인터페이스
- Create: `lib/data/local_feature_repository.dart` - 로컬 기능 데이터
- Create: `lib/features/catalog/feature_catalog_screen.dart` - 첫 화면 카탈로그
- Create: `lib/features/catalog/feature_card.dart` - 기능 카드 위젯
- Create: `lib/features/detail/feature_detail_screen.dart` - 상세 화면과 탭
- Create: `lib/features/demos/demo_state.dart` - 데모 공통 상태 모델
- Create: `lib/features/demos/demo_registry.dart` - 기능 ID와 데모 위젯 매핑
- Create: `lib/features/demos/camera_demo.dart` - 카메라 데모
- Create: `lib/features/demos/sensor_demo.dart` - 센서 데모
- Create: `lib/features/demos/biometric_demo.dart` - 생체 인증 데모
- Modify: `android/app/src/main/AndroidManifest.xml` - 카메라/생체 인증 권한
- Modify: `ios/Runner/Info.plist` - 카메라/마이크/모션/생체 인증 설명
- Create: `test/models/feature_spec_test.dart` - 메타데이터 모델 테스트
- Create: `test/data/local_feature_repository_test.dart` - 로컬 데이터 검증
- Create: `test/features/catalog/feature_catalog_screen_test.dart` - 카탈로그 UI 테스트
- Create: `test/features/detail/feature_detail_screen_test.dart` - 상세 UI 테스트

## Task 1: Flutter 프로젝트 생성과 의존성 설정

**Files:**

- Create: `pubspec.yaml`
- Create: `lib/main.dart`
- Modify: `.gitignore`

- [ ] **Step 1: Flutter 프로젝트 생성**

Run:

```powershell
flutter create --platforms=android,ios --project-name flutter_mobile_feature_lab .
```

Expected: `lib/main.dart`, `pubspec.yaml`, `android/`, `ios/`, `test/`가 생성된다.

- [ ] **Step 2: Git 초기화**

Run:

```powershell
git init
```

Expected: `.git/` 폴더가 생성된다.

- [ ] **Step 3: 의존성 추가**

Run:

```powershell
flutter pub add camera sensors_plus local_auth
```

Expected: `pubspec.yaml`과 `pubspec.lock`에 세 패키지가 추가된다.

- [ ] **Step 4: 기본 앱 코드 교체**

Replace `lib/main.dart` with:

```dart
import 'package:flutter/material.dart';

import 'data/local_feature_repository.dart';
import 'features/catalog/feature_catalog_screen.dart';

void main() {
  runApp(const FeatureLabApp());
}

class FeatureLabApp extends StatelessWidget {
  const FeatureLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile Feature Lab',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF006D77)),
        useMaterial3: true,
      ),
      home: FeatureCatalogScreen(repository: LocalFeatureRepository()),
    );
  }
}
```

- [ ] **Step 5: 정적 분석 실행**

Run:

```powershell
flutter analyze
```

Expected: 이 시점에는 아직 참조 파일이 없으므로 `Target of URI doesn't exist` 오류가 발생한다. 다음 Task에서 필요한 파일을 만든다.

- [ ] **Step 6: 커밋**

Run:

```powershell
git add .
git commit -m "chore: scaffold flutter mobile app"
```

Expected: 프로젝트 생성 커밋이 만들어진다.

## Task 2: 기능 메타데이터 모델 작성

**Files:**

- Create: `lib/models/feature_spec.dart`
- Test: `test/models/feature_spec_test.dart`

- [ ] **Step 1: 실패하는 모델 테스트 작성**

Create `test/models/feature_spec_test.dart`:

```dart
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
      plugin: PluginInfo(name: 'camera', packageUrl: 'https://pub.dev/packages/camera'),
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
```

- [ ] **Step 2: 테스트 실패 확인**

Run:

```powershell
flutter test test/models/feature_spec_test.dart
```

Expected: `Target of URI doesn't exist` 또는 `Undefined class 'FeatureSpec'`로 실패한다.

- [ ] **Step 3: 모델 구현**

Create `lib/models/feature_spec.dart`:

```dart
enum DemoType { camera, sensor, biometric, planned }

enum ImplementationStatus { ready, planned, unavailable }

enum DocumentationSourceType { flutter, pubDev, android, apple }

class FeatureSpec {
  const FeatureSpec({
    required this.id,
    required this.name,
    required this.category,
    required this.summary,
    required this.description,
    required this.demoType,
    required this.implementationStatus,
    required this.plugin,
    required this.versions,
    required this.platformSupport,
    required this.permissions,
    required this.docsLinks,
  });

  final String id;
  final String name;
  final String category;
  final String summary;
  final String description;
  final DemoType demoType;
  final ImplementationStatus implementationStatus;
  final PluginInfo plugin;
  final FeatureVersions versions;
  final PlatformSupport platformSupport;
  final List<PermissionInfo> permissions;
  final List<DocumentationLink> docsLinks;
}

class PluginInfo {
  const PluginInfo({required this.name, required this.packageUrl});

  final String name;
  final String packageUrl;
}

class FeatureVersions {
  const FeatureVersions({
    required this.flutterSdk,
    required this.dartSdk,
    required this.plugin,
    required this.android,
    required this.ios,
  });

  final VersionInfo flutterSdk;
  final VersionInfo dartSdk;
  final VersionInfo plugin;
  final VersionInfo android;
  final VersionInfo ios;
}

class VersionInfo {
  const VersionInfo({this.introduced, this.recommended, this.notes = const []});

  final String? introduced;
  final String? recommended;
  final List<String> notes;
}

class PlatformSupport {
  const PlatformSupport({required this.android, required this.ios});

  final PlatformSupportEntry android;
  final PlatformSupportEntry ios;
}

class PlatformSupportEntry {
  const PlatformSupportEntry({
    required this.supported,
    required this.minimumOs,
    required this.requiresPermission,
    this.setupNotes = const [],
    this.limitations = const [],
  });

  final bool supported;
  final String minimumOs;
  final bool requiresPermission;
  final List<String> setupNotes;
  final List<String> limitations;
}

class PermissionInfo {
  const PermissionInfo({
    required this.name,
    required this.android,
    required this.ios,
    required this.reason,
  });

  final String name;
  final String android;
  final String ios;
  final String reason;
}

class DocumentationLink {
  const DocumentationLink({
    required this.label,
    required this.url,
    required this.sourceType,
  });

  final String label;
  final String url;
  final DocumentationSourceType sourceType;
}
```

- [ ] **Step 4: 모델 테스트 통과 확인**

Run:

```powershell
flutter test test/models/feature_spec_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 5: 커밋**

Run:

```powershell
git add lib/models/feature_spec.dart test/models/feature_spec_test.dart
git commit -m "feat: add feature metadata model"
```

Expected: 모델 커밋이 만들어진다.

## Task 3: 로컬 기능 저장소 작성

**Files:**

- Create: `lib/data/feature_repository.dart`
- Create: `lib/data/local_feature_repository.dart`
- Test: `test/data/local_feature_repository_test.dart`

- [ ] **Step 1: 저장소 테스트 작성**

Create `test/data/local_feature_repository_test.dart`:

```dart
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/models/feature_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LocalFeatureRepository exposes three ready demos and planned features', () {
    final repository = LocalFeatureRepository();
    final features = repository.getFeatures();

    expect(features.where((item) => item.implementationStatus == ImplementationStatus.ready), hasLength(3));
    expect(features.map((item) => item.id), containsAll(['camera', 'sensor', 'biometric']));
    expect(features.every((item) => item.docsLinks.isNotEmpty), isTrue);
  });

  test('findById returns matching feature or null', () {
    final repository = LocalFeatureRepository();

    expect(repository.findById('camera')?.demoType, DemoType.camera);
    expect(repository.findById('missing'), isNull);
  });
}
```

- [ ] **Step 2: 실패 확인**

Run:

```powershell
flutter test test/data/local_feature_repository_test.dart
```

Expected: `Target of URI doesn't exist`로 실패한다.

- [ ] **Step 3: 저장소 인터페이스 작성**

Create `lib/data/feature_repository.dart`:

```dart
import '../models/feature_spec.dart';

abstract class FeatureRepository {
  List<FeatureSpec> getFeatures();

  FeatureSpec? findById(String id) {
    for (final feature in getFeatures()) {
      if (feature.id == id) {
        return feature;
      }
    }
    return null;
  }
}
```

- [ ] **Step 4: 로컬 데이터 작성**

Create `lib/data/local_feature_repository.dart` with the complete local dataset:

```dart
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
    plugin: PluginInfo(name: 'camera', packageUrl: 'https://pub.dev/packages/camera'),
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
      DocumentationLink(label: 'camera package', url: 'https://pub.dev/packages/camera', sourceType: DocumentationSourceType.pubDev),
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
    plugin: PluginInfo(name: 'sensors_plus', packageUrl: 'https://pub.dev/packages/sensors_plus'),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'Flutter 3.19.0+'),
      dartSdk: VersionInfo(recommended: 'Dart 3.3.0 이상, 4.0.0 미만'),
      plugin: VersionInfo(recommended: 'flutter pub add sensors_plus로 확인한 최신 호환 버전'),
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
      DocumentationLink(label: 'sensors_plus package', url: 'https://pub.dev/packages/sensors_plus', sourceType: DocumentationSourceType.pubDev),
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
    plugin: PluginInfo(name: 'local_auth', packageUrl: 'https://pub.dev/packages/local_auth'),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: 'pub.dev local_auth 요구사항 확인 필요'),
      dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
      plugin: VersionInfo(recommended: 'flutter pub add local_auth로 확인한 최신 호환 버전'),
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
      DocumentationLink(label: 'local_auth package', url: 'https://pub.dev/packages/local_auth', sourceType: DocumentationSourceType.pubDev),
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
    plugin: PluginInfo(name: 'geolocator', packageUrl: 'https://pub.dev/packages/geolocator'),
    versions: FeatureVersions(
      flutterSdk: VersionInfo(recommended: '구현 시 확인'),
      dartSdk: VersionInfo(recommended: '구현 시 확인'),
      plugin: VersionInfo(recommended: '구현 시 확인'),
      android: VersionInfo(recommended: '구현 시 확인'),
      ios: VersionInfo(recommended: '구현 시 확인'),
    ),
    platformSupport: PlatformSupport(
      android: PlatformSupportEntry(supported: true, minimumOs: '구현 시 확인', requiresPermission: true),
      ios: PlatformSupportEntry(supported: true, minimumOs: '구현 시 확인', requiresPermission: true),
    ),
    permissions: [
      PermissionInfo(name: 'Location', android: 'ACCESS_FINE_LOCATION', ios: 'NSLocationWhenInUseUsageDescription', reason: '현재 위치 조회에 필요합니다.'),
    ],
    docsLinks: [
      DocumentationLink(label: 'geolocator package', url: 'https://pub.dev/packages/geolocator', sourceType: DocumentationSourceType.pubDev),
    ],
  ),
];
```

- [ ] **Step 5: 저장소 테스트 통과 확인**

Run:

```powershell
flutter test test/data/local_feature_repository_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 6: 커밋**

Run:

```powershell
git add lib/data lib/models test/data
git commit -m "feat: add local feature repository"
```

Expected: 로컬 데이터 커밋이 만들어진다.

## Task 4: 카탈로그 화면 구현

**Files:**

- Create: `lib/features/catalog/feature_card.dart`
- Create: `lib/features/catalog/feature_catalog_screen.dart`
- Test: `test/features/catalog/feature_catalog_screen_test.dart`

- [ ] **Step 1: 카탈로그 UI 테스트 작성**

Create `test/features/catalog/feature_catalog_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/features/catalog/feature_catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('catalog renders feature cards with platform badges', (tester) async {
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
```

- [ ] **Step 2: 실패 확인**

Run:

```powershell
flutter test test/features/catalog/feature_catalog_screen_test.dart
```

Expected: 카탈로그 위젯 파일이 없어 실패한다.

- [ ] **Step 3: 기능 카드 구현**

Create `lib/features/catalog/feature_card.dart`:

```dart
import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';

class FeatureCard extends StatelessWidget {
  const FeatureCard({required this.feature, required this.onTap, super.key});

  final FeatureSpec feature;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusText = switch (feature.implementationStatus) {
      ImplementationStatus.ready => '준비됨',
      ImplementationStatus.planned => '예정',
      ImplementationStatus.unavailable => '사용 불가',
    };

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(feature.name, style: Theme.of(context).textTheme.titleLarge),
                  ),
                  Chip(label: Text(statusText)),
                ],
              ),
              const SizedBox(height: 8),
              Text(feature.summary),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const Chip(label: Text('Android')),
                  const Chip(label: Text('iOS')),
                  Chip(label: Text(feature.category)),
                  Chip(label: Text(feature.plugin.name)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: 카탈로그 화면 구현**

Create `lib/features/catalog/feature_catalog_screen.dart`:

```dart
import 'package:flutter/material.dart';

import '../../data/feature_repository.dart';
import '../detail/feature_detail_screen.dart';
import 'feature_card.dart';

class FeatureCatalogScreen extends StatelessWidget {
  const FeatureCatalogScreen({required this.repository, super.key});

  final FeatureRepository repository;

  @override
  Widget build(BuildContext context) {
    final features = repository.getFeatures();

    return Scaffold(
      appBar: AppBar(title: const Text('Mobile Feature Lab')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          final feature = features[index];
          return FeatureCard(
            feature: feature,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FeatureDetailScreen(feature: feature),
                ),
              );
            },
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: features.length,
      ),
    );
  }
}
```

- [ ] **Step 5: 임시 상세 화면 스텁 추가**

Create `lib/features/detail/feature_detail_screen.dart`:

```dart
import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';

class FeatureDetailScreen extends StatelessWidget {
  const FeatureDetailScreen({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(feature.name)),
      body: Center(child: Text(feature.description)),
    );
  }
}
```

- [ ] **Step 6: 테스트 통과 확인**

Run:

```powershell
flutter test test/features/catalog/feature_catalog_screen_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 7: 커밋**

Run:

```powershell
git add lib/features/catalog lib/features/detail test/features/catalog
git commit -m "feat: add feature catalog"
```

Expected: 카탈로그 커밋이 만들어진다.

## Task 5: 상세 화면과 데모 레지스트리 구현

**Files:**

- Create: `lib/features/demos/demo_state.dart`
- Create: `lib/features/demos/demo_registry.dart`
- Modify: `lib/features/detail/feature_detail_screen.dart`
- Test: `test/features/detail/feature_detail_screen_test.dart`

- [ ] **Step 1: 상세 화면 테스트 작성**

Create `test/features/detail/feature_detail_screen_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/features/detail/feature_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('detail renders demo area and four metadata tabs', (tester) async {
    final feature = LocalFeatureRepository().findById('camera')!;

    await tester.pumpWidget(MaterialApp(home: FeatureDetailScreen(feature: feature)));

    expect(find.text('카메라'), findsWidgets);
    expect(find.text('데모'), findsOneWidget);
    expect(find.text('개요'), findsOneWidget);
    expect(find.text('버전'), findsOneWidget);
    expect(find.text('플랫폼'), findsOneWidget);
    expect(find.text('권한'), findsOneWidget);
  });
}
```

- [ ] **Step 2: 실패 확인**

Run:

```powershell
flutter test test/features/detail/feature_detail_screen_test.dart
```

Expected: `데모` 또는 탭 텍스트를 찾지 못해 실패한다.

- [ ] **Step 3: 데모 상태 모델 작성**

Create `lib/features/demos/demo_state.dart`:

```dart
enum DemoRunStatus { ready, permissionRequired, running, success, failure, unsupported }

class DemoState {
  const DemoState({required this.status, required this.message});

  final DemoRunStatus status;
  final String message;
}
```

- [ ] **Step 4: 데모 레지스트리 작성**

Create `lib/features/demos/demo_registry.dart`:

```dart
import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';

class DemoRegistry extends StatelessWidget {
  const DemoRegistry({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return switch (feature.demoType) {
      DemoType.camera => _DemoPlaceholder(title: '카메라 데모', message: '카메라 미리보기와 촬영 기능을 실행합니다.'),
      DemoType.sensor => _DemoPlaceholder(title: '센서 데모', message: '가속도계 값을 실시간으로 표시합니다.'),
      DemoType.biometric => _DemoPlaceholder(title: '생체 인증 데모', message: 'OS 인증 프롬프트를 실행합니다.'),
      DemoType.planned => const _DemoPlaceholder(title: '예정된 기능', message: '이 기능은 MVP 이후 구현됩니다.'),
    };
  }
}

class _DemoPlaceholder extends StatelessWidget {
  const _DemoPlaceholder({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: 상세 화면 구현**

Replace `lib/features/detail/feature_detail_screen.dart`:

```dart
import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';
import '../demos/demo_registry.dart';

class FeatureDetailScreen extends StatelessWidget {
  const FeatureDetailScreen({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(feature.name),
          bottom: const TabBar(
            tabs: [
              Tab(text: '개요'),
              Tab(text: '버전'),
              Tab(text: '플랫폼'),
              Tab(text: '권한'),
            ],
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DemoRegistry(feature: feature),
            const SizedBox(height: 16),
            SizedBox(
              height: 360,
              child: TabBarView(
                children: [
                  _OverviewTab(feature: feature),
                  _VersionsTab(feature: feature),
                  _PlatformTab(feature: feature),
                  _PermissionsTab(feature: feature),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.feature});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return _InfoSection(children: [Text(feature.description)]);
  }
}

class _VersionsTab extends StatelessWidget {
  const _VersionsTab({required this.feature});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    final versions = feature.versions;
    return _InfoSection(
      children: [
        _InfoLine(label: 'Flutter SDK', value: versions.flutterSdk.recommended ?? versions.flutterSdk.introduced ?? '정보 없음'),
        _InfoLine(label: 'Dart SDK', value: versions.dartSdk.recommended ?? versions.dartSdk.introduced ?? '정보 없음'),
        _InfoLine(label: 'Plugin', value: versions.plugin.recommended ?? versions.plugin.introduced ?? '정보 없음'),
        _InfoLine(label: 'Android', value: versions.android.introduced ?? versions.android.recommended ?? '정보 없음'),
        _InfoLine(label: 'iOS', value: versions.ios.introduced ?? versions.ios.recommended ?? '정보 없음'),
      ],
    );
  }
}

class _PlatformTab extends StatelessWidget {
  const _PlatformTab({required this.feature});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      children: [
        _InfoLine(label: 'Android', value: feature.platformSupport.android.minimumOs),
        _InfoLine(label: 'iOS', value: feature.platformSupport.ios.minimumOs),
      ],
    );
  }
}

class _PermissionsTab extends StatelessWidget {
  const _PermissionsTab({required this.feature});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return _InfoSection(
      children: [
        for (final permission in feature.permissions)
          _InfoLine(label: permission.name, value: permission.reason),
      ],
    );
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}
```

- [ ] **Step 6: 상세 화면 테스트 통과 확인**

Run:

```powershell
flutter test test/features/detail/feature_detail_screen_test.dart
```

Expected: `All tests passed!`

- [ ] **Step 7: 커밋**

Run:

```powershell
git add lib/features/detail lib/features/demos test/features/detail
git commit -m "feat: add feature detail layout"
```

Expected: 상세 화면 커밋이 만들어진다.

## Task 6: 네이티브 데모 위젯 구현

**Files:**

- Create: `lib/features/demos/camera_demo.dart`
- Create: `lib/features/demos/sensor_demo.dart`
- Create: `lib/features/demos/biometric_demo.dart`
- Modify: `lib/features/demos/demo_registry.dart`

- [ ] **Step 1: 카메라 데모 작성**

Create `lib/features/demos/camera_demo.dart`:

```dart
// 카메라 미리보기와 사진 촬영을 시연합니다.
// Plugin: camera
// Android: CAMERA 권한이 필요합니다.
// iOS: NSCameraUsageDescription이 필요합니다.
// Reference: https://pub.dev/packages/camera

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraDemo extends StatefulWidget {
  const CameraDemo({super.key});

  @override
  State<CameraDemo> createState() => _CameraDemoState();
}

class _CameraDemoState extends State<CameraDemo> {
  CameraController? _controller;
  String _message = '카메라를 초기화하는 중입니다.';
  XFile? _lastCapture;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _message = '사용 가능한 카메라가 없습니다.');
        return;
      }

      final controller = CameraController(cameras.first, ResolutionPreset.medium);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _message = '카메라가 준비되었습니다.';
      });
    } catch (error) {
      if (mounted) {
        setState(() => _message = '카메라 초기화 실패: $error');
      }
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      setState(() => _message = '카메라가 아직 준비되지 않았습니다.');
      return;
    }

    try {
      final capture = await controller.takePicture();
      setState(() {
        _lastCapture = capture;
        _message = '촬영 완료: ${capture.name}';
      });
    } catch (error) {
      setState(() => _message = '촬영 실패: $error');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            if (controller != null && controller.value.isInitialized)
              AspectRatio(aspectRatio: controller.value.aspectRatio, child: CameraPreview(controller))
            else
              const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
            const SizedBox(height: 12),
            Text(_message),
            if (_lastCapture != null) Text('마지막 파일: ${_lastCapture!.path}'),
            const SizedBox(height: 12),
            FilledButton(onPressed: _capture, child: const Text('촬영')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: 센서 데모 작성**

Create `lib/features/demos/sensor_demo.dart`:

```dart
// 가속도계 스트림을 사용해 기기 움직임을 시연합니다.
// Plugin: sensors_plus
// Android: 일반 가속도계 사용에는 별도 런타임 권한이 없습니다.
// iOS: 일부 모션 데이터에는 NSMotionUsageDescription이 필요할 수 있습니다.
// Reference: https://pub.dev/packages/sensors_plus

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

class SensorDemo extends StatefulWidget {
  const SensorDemo({super.key});

  @override
  State<SensorDemo> createState() => _SensorDemoState();
}

class _SensorDemoState extends State<SensorDemo> {
  StreamSubscription<AccelerometerEvent>? _subscription;
  AccelerometerEvent? _event;
  String _message = '센서 스트림을 기다리는 중입니다.';

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _subscription?.cancel();
    _subscription = accelerometerEventStream().listen(
      (event) {
        setState(() {
          _event = event;
          _message = '센서 데이터 수신 중';
        });
      },
      onError: (Object error) {
        setState(() => _message = '센서 스트림 오류: $error');
      },
      cancelOnError: true,
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;
    final magnitude = event == null ? 0.0 : math.min(1.0, math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z) / 20.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: magnitude),
            const SizedBox(height: 12),
            Text(_message),
            Text('x: ${event?.x.toStringAsFixed(2) ?? '-'}'),
            Text('y: ${event?.y.toStringAsFixed(2) ?? '-'}'),
            Text('z: ${event?.z.toStringAsFixed(2) ?? '-'}'),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _subscribe, child: const Text('재시도')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: 생체 인증 데모 작성**

Create `lib/features/demos/biometric_demo.dart`:

```dart
// OS 기본 로컬 인증 프롬프트를 시연합니다.
// Plugin: local_auth
// Android: USE_BIOMETRIC 권한과 Android SDK 24+ 지원을 확인합니다.
// iOS: Face ID 사용 시 NSFaceIDUsageDescription이 필요합니다.
// Reference: https://pub.dev/packages/local_auth

import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class BiometricDemo extends StatefulWidget {
  const BiometricDemo({super.key});

  @override
  State<BiometricDemo> createState() => _BiometricDemoState();
}

class _BiometricDemoState extends State<BiometricDemo> {
  final LocalAuthentication _auth = LocalAuthentication();
  String _message = '지원 여부를 확인하세요.';

  Future<void> _checkSupport() async {
    try {
      final canCheckBiometrics = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      final biometrics = await _auth.getAvailableBiometrics();
      setState(() {
        _message = '생체 인증 가능: $canCheckBiometrics, 기기 인증 지원: $isDeviceSupported, 등록됨: ${biometrics.join(', ')}';
      });
    } catch (error) {
      setState(() => _message = '지원 여부 확인 실패: $error');
    }
  }

  Future<void> _authenticate() async {
    try {
      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Mobile Feature Lab 데모를 위해 인증해 주세요.',
      );
      setState(() => _message = didAuthenticate ? '인증 성공' : '인증 실패 또는 취소');
    } catch (error) {
      setState(() => _message = '인증 오류: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(_message),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(onPressed: _checkSupport, child: const Text('지원 확인')),
                FilledButton(onPressed: _authenticate, child: const Text('인증 실행')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 4: 데모 레지스트리 연결**

Replace `lib/features/demos/demo_registry.dart`:

```dart
import 'package:flutter/material.dart';

import '../../models/feature_spec.dart';
import 'biometric_demo.dart';
import 'camera_demo.dart';
import 'sensor_demo.dart';

class DemoRegistry extends StatelessWidget {
  const DemoRegistry({required this.feature, super.key});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return switch (feature.demoType) {
      DemoType.camera => const CameraDemo(),
      DemoType.sensor => const SensorDemo(),
      DemoType.biometric => const BiometricDemo(),
      DemoType.planned => const _PlannedDemo(),
    };
  }
}

class _PlannedDemo extends StatelessWidget {
  const _PlannedDemo();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            const Text('이 기능은 MVP 이후 구현됩니다.'),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 5: 분석 실행**

Run:

```powershell
flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 6: 테스트 실행**

Run:

```powershell
flutter test
```

Expected: `All tests passed!`

- [ ] **Step 7: 커밋**

Run:

```powershell
git add lib/features/demos
git commit -m "feat: add mobile feature demos"
```

Expected: 데모 위젯 커밋이 만들어진다.

## Task 7: Android/iOS 권한 설정

**Files:**

- Modify: `android/app/src/main/AndroidManifest.xml`
- Modify: `ios/Runner/Info.plist`

- [ ] **Step 1: Android 권한 추가**

In `android/app/src/main/AndroidManifest.xml`, add these permission entries directly under the root `<manifest>` element and before `<application>`:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.USE_BIOMETRIC" />
```

Expected: manifest에 카메라와 생체 인증 권한이 선언된다.

- [ ] **Step 2: iOS 권한 설명 추가**

In `ios/Runner/Info.plist`, add these keys inside the top-level `<dict>`:

```xml
<key>NSCameraUsageDescription</key>
<string>카메라 데모에서 미리보기와 사진 촬영을 보여주기 위해 카메라 접근이 필요합니다.</string>
<key>NSMicrophoneUsageDescription</key>
<string>카메라 플러그인의 영상 기능 호환성을 위해 마이크 접근 설명을 제공합니다.</string>
<key>NSMotionUsageDescription</key>
<string>센서 데모에서 기기 움직임 데이터를 표시하기 위해 모션 접근 설명을 제공합니다.</string>
<key>NSFaceIDUsageDescription</key>
<string>생체 인증 데모에서 Face ID 인증을 보여주기 위해 사용합니다.</string>
```

Expected: iOS 런타임 권한 설명이 준비된다.

- [ ] **Step 3: Android 빌드 확인**

Run:

```powershell
flutter build apk --debug
```

Expected: `Built build\app\outputs\flutter-apk\app-debug.apk`

- [ ] **Step 4: iOS 설정 확인**

Run on macOS only:

```bash
flutter build ios --debug --no-codesign
```

Expected: iOS 프로젝트 설정 오류가 없으면 빌드가 진행된다. Windows 환경에서는 이 단계는 실행하지 않고 파일 변경만 검토한다.

- [ ] **Step 5: 커밋**

Run:

```powershell
git add android/app/src/main/AndroidManifest.xml ios/Runner/Info.plist
git commit -m "chore: configure mobile permissions"
```

Expected: 권한 설정 커밋이 만들어진다.

## Task 8: 전체 검증과 실행 확인

**Files:**

- Modify only if verification exposes a concrete issue.

- [ ] **Step 1: 포맷**

Run:

```powershell
dart format lib test
```

Expected: 변경된 Dart 파일이 포맷된다.

- [ ] **Step 2: 정적 분석**

Run:

```powershell
flutter analyze
```

Expected: `No issues found!`

- [ ] **Step 3: 테스트**

Run:

```powershell
flutter test
```

Expected: `All tests passed!`

- [ ] **Step 4: Android 에뮬레이터 또는 기기에서 실행**

Run:

```powershell
flutter run -d android
```

Expected: 앱이 실행되고 카탈로그 첫 화면에 카메라, 센서, 생체 인증 카드가 보인다.

- [ ] **Step 5: 수동 점검**

확인 항목:

- 카메라 카드 진입 후 권한 요청 또는 미리보기가 표시된다.
- 센서 카드 진입 후 기기 움직임에 따라 값 또는 인디케이터가 바뀐다.
- 생체 인증 카드 진입 후 지원 확인 버튼과 인증 실행 버튼이 동작한다.
- 예정 기능은 데모 영역에 MVP 이후 구현 문구를 표시한다.
- 상세 화면의 개요, 버전, 플랫폼, 권한 탭이 모두 표시된다.

- [ ] **Step 6: 최종 커밋**

Run:

```powershell
git status --short
git add .
git commit -m "test: verify mobile feature lab mvp"
```

Expected: 검증 후 남은 변경이 있으면 커밋된다. 변경이 없으면 `nothing to commit`이 출력된다.

## Self-Review

Spec coverage:

- 모바일 전용 Flutter 앱: Task 1에서 `--platforms=android,ios`로 생성한다.
- 기능 카드 중심 첫 화면: Task 4에서 구현한다.
- 상세 화면 데모 우선 + 탭 구조: Task 5에서 구현한다.
- 로컬 데이터 + 향후 원격 교체 가능 구조: Task 3의 `FeatureRepository` 인터페이스로 반영한다.
- 카메라/센서/생체 인증 MVP 데모: Task 6에서 구현한다.
- Android/iOS 권한과 설정 분리: Task 3 데이터와 Task 7 설정에 반영한다.
- 주석과 참고 문서 출처: Task 6 파일 헤더 주석과 Task 3 `docsLinks`에 반영한다.
- 테스트 전략: Task 2-5의 모델/데이터/UI 테스트와 Task 8 검증에 반영한다.

Placeholder scan:

- 이 계획은 빈 구현 지시나 미완성 작업 지시를 남기지 않는다.
- 예정 기능은 제품 상태명으로만 사용하며, 구현 범위에서 제외됨을 명시한다.

Type consistency:

- `FeatureSpec`, `FeatureVersions`, `PlatformSupport`, `DemoType`, `ImplementationStatus`는 Task 2에서 정의한 이름을 이후 Task에서 그대로 사용한다.
- `FeatureRepository.getFeatures()`와 `findById()`는 Task 3 이후 UI와 테스트에서 같은 시그니처로 사용한다.
- `DemoRegistry(feature: feature)`는 Task 5에서 정의하고 Task 6에서 같은 생성자를 유지한다.
