# Mobile Feature Update Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add three working mobile-only demos for location, media picking, and share sheet, while showing push notifications, deep links, platform channels, and background work as planned release features.

**Architecture:** Keep the existing metadata-driven Flutter structure. Extend `DemoType`, `LocalFeatureRepository`, and `DemoRegistry`; place each native demo in its own focused widget under `lib/features/demos`.

**Tech Stack:** Flutter, Dart, `geolocator`, `image_picker`, `share_plus`, `flutter_test`.

---

## File Structure

- Modify `pubspec.yaml`: add `geolocator`, `image_picker`, `share_plus`.
- Modify `lib/models/feature_spec.dart`: add `location`, `mediaPicker`, `shareSheet` enum values.
- Modify `lib/data/local_feature_repository.dart`: add ready feature metadata for location/media/share and planned metadata for push/deep link/platform channel/background work.
- Modify `lib/features/demos/demo_registry.dart`: map new demo types to new widgets and update planned copy.
- Create `lib/features/demos/location_demo.dart`: location service, permission, and coordinate demo.
- Create `lib/features/demos/media_picker_demo.dart`: OS image picker demo.
- Create `lib/features/demos/share_sheet_demo.dart`: OS share sheet demo.
- Modify `android/app/src/main/AndroidManifest.xml`: add location permissions.
- Modify `ios/Runner/Info.plist`: add location and photo-library usage descriptions.
- Modify `test/data/local_feature_repository_test.dart`: assert new ready/planned feature inventory and metadata completeness.
- Create `test/features/demos/demo_registry_test.dart`: assert registry renders the new demo cards and planned release copy.
- Modify `test/features/detail/feature_detail_screen_test.dart`: keep location detail test valid for a ready feature.

---

### Task 1: Add Feature Types and Metadata Tests

**Files:**
- Modify: `lib/models/feature_spec.dart`
- Modify: `test/data/local_feature_repository_test.dart`

- [ ] **Step 1: Write the failing metadata tests**

Replace `test/data/local_feature_repository_test.dart` with:

```dart
import 'package:flutter_mobile_feature_lab/data/local_feature_repository.dart';
import 'package:flutter_mobile_feature_lab/models/feature_spec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'LocalFeatureRepository exposes six ready demos and planned release features',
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
        ]),
      );
      expect(readyFeatures, hasLength(6));
      expect(
        plannedFeatures,
        containsAll([
          'push-notification',
          'deep-link',
          'platform-channel',
          'background-task',
        ]),
      );
      expect(features.every((item) => item.docsLinks.isNotEmpty), isTrue);
    },
  );

  test('all ready mobile demos have platform, permission, and version metadata', () {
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
  });

  test('findById returns matching feature or null', () {
    final repository = LocalFeatureRepository();

    expect(repository.findById('camera')?.demoType, DemoType.camera);
    expect(repository.findById('location')?.demoType, DemoType.location);
    expect(
      repository.findById('media-picker')?.demoType,
      DemoType.mediaPicker,
    );
    expect(
      repository.findById('share-sheet')?.demoType,
      DemoType.shareSheet,
    );
    expect(repository.findById('missing'), isNull);
  });
}
```

- [ ] **Step 2: Run the test and verify it fails**

Run: `flutter test test/data/local_feature_repository_test.dart`

Expected: FAIL because `DemoType.location`, `DemoType.mediaPicker`, and `DemoType.shareSheet` do not exist yet, and the repository still exposes only three ready demos.

- [ ] **Step 3: Add the new enum values**

Change `lib/models/feature_spec.dart` enum to:

```dart
enum DemoType { camera, sensor, biometric, location, mediaPicker, shareSheet, planned }
```

- [ ] **Step 4: Run the test again**

Run: `flutter test test/data/local_feature_repository_test.dart`

Expected: FAIL because the repository metadata has not been expanded yet.

---

### Task 2: Add Dependencies

**Files:**
- Modify: `pubspec.yaml`
- Modify: `pubspec.lock`

- [ ] **Step 1: Add packages with Flutter**

Run:

```powershell
flutter pub add geolocator image_picker share_plus
```

Expected: `pubspec.yaml` includes `geolocator`, `image_picker`, and `share_plus`; `pubspec.lock` is updated.

- [ ] **Step 2: Verify package resolution**

Run: `flutter pub get`

Expected: PASS with dependency resolution completed.

---

### Task 3: Expand Local Feature Metadata

**Files:**
- Modify: `lib/data/local_feature_repository.dart`
- Test: `test/data/local_feature_repository_test.dart`

- [ ] **Step 1: Add ready metadata for location**

Append a `FeatureSpec` in `_features`:

```dart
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
    plugin: VersionInfo(recommended: 'flutter pub add geolocator로 확인한 최신 호환 버전'),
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
```

- [ ] **Step 2: Add ready metadata for media picker**

Append:

```dart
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
    plugin: VersionInfo(recommended: 'flutter pub add image_picker로 확인한 최신 호환 버전'),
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
```

- [ ] **Step 3: Add ready metadata for share sheet**

Append:

```dart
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
    plugin: VersionInfo(recommended: 'flutter pub add share_plus로 확인한 최신 호환 버전'),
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
```

- [ ] **Step 4: Replace old planned location and add planned release metadata**

Remove the old planned `location` entry. Add planned entries with ids `push-notification`, `deep-link`, `platform-channel`, and `background-task`. Use `DemoType.planned`, `ImplementationStatus.planned`, package URLs for representative packages or official docs, non-empty Android/iOS platform entries, one permission entry, and one documentation link per feature.

- [ ] **Step 5: Run metadata tests**

Run: `flutter test test/data/local_feature_repository_test.dart`

Expected: PASS.

- [ ] **Step 6: Commit metadata changes**

Run:

```powershell
git add lib/models/feature_spec.dart lib/data/local_feature_repository.dart test/data/local_feature_repository_test.dart pubspec.yaml pubspec.lock
git commit -m "feat: add mobile feature metadata"
```

Expected: Commit succeeds.

---

### Task 4: Add Demo Registry Tests

**Files:**
- Create: `test/features/demos/demo_registry_test.dart`
- Modify: `lib/features/demos/demo_registry.dart`

- [ ] **Step 1: Write failing registry tests**

Create `test/features/demos/demo_registry_test.dart`:

```dart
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

  testWidgets('registry renders planned release copy', (tester) async {
    final feature = LocalFeatureRepository().findById('deep-link')!;

    await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

    expect(find.text('이후 업데이트 예정'), findsOneWidget);
    expect(find.textContaining('아직 실행 데모는 제공하지 않습니다'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run the registry tests and verify they fail**

Run: `flutter test test/features/demos/demo_registry_test.dart`

Expected: FAIL because new demo files and registry mappings do not exist yet.

---

### Task 5: Implement Location Demo

**Files:**
- Create: `lib/features/demos/location_demo.dart`
- Modify: `lib/features/demos/demo_registry.dart`
- Test: `test/features/demos/demo_registry_test.dart`

- [ ] **Step 1: Create location demo widget**

Create `lib/features/demos/location_demo.dart`:

```dart
// 기능 목적: geolocator 패키지로 위치 서비스 및 권한 상태를 확인하고 현재 좌표를 조회합니다.
// 사용하는 플러그인: geolocator.
// Android/iOS 권한 또는 설정 차이: Android는 위치 권한, iOS는 NSLocationWhenInUseUsageDescription이 필요합니다.
// 참고 문서: https://pub.dev/packages/geolocator

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationDemo extends StatefulWidget {
  const LocationDemo({super.key});

  @override
  State<LocationDemo> createState() => _LocationDemoState();
}

class _LocationDemoState extends State<LocationDemo> {
  String _message = '현재 위치 조회를 실행하세요.';
  Position? _position;
  bool _isLoading = false;

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
      _message = '위치 서비스와 권한을 확인하는 중입니다.';
      _position = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _setFailure('위치 서비스가 꺼져 있습니다. 기기 설정에서 위치 서비스를 켜세요.');
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        _setFailure('위치 권한이 거부되었습니다.');
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        _setFailure('위치 권한이 영구 거부되었습니다. 앱 설정에서 권한을 허용하세요.');
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      if (!mounted) {
        return;
      }

      setState(() {
        _position = position;
        _message = '현재 위치 조회 완료';
      });
    } catch (error) {
      _setFailure('위치 조회 실패: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _setFailure(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text('위치 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(_message),
            if (position != null) ...[
              const SizedBox(height: 12),
              Text('위도: ${position.latitude.toStringAsFixed(6)}'),
              Text('경도: ${position.longitude.toStringAsFixed(6)}'),
              Text('정확도: ${position.accuracy.toStringAsFixed(1)} m'),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isLoading ? null : _getCurrentLocation,
              icon: _isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.my_location),
              label: const Text('현재 위치 조회'),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Map the location demo in the registry**

In `lib/features/demos/demo_registry.dart`, import `location_demo.dart` and add:

```dart
DemoType.location => const LocationDemo(),
```

- [ ] **Step 3: Run registry tests**

Run: `flutter test test/features/demos/demo_registry_test.dart`

Expected: FAIL only for media picker and share sheet mappings.

---

### Task 6: Implement Media Picker Demo

**Files:**
- Create: `lib/features/demos/media_picker_demo.dart`
- Modify: `lib/features/demos/demo_registry.dart`
- Test: `test/features/demos/demo_registry_test.dart`

- [ ] **Step 1: Create media picker demo widget**

Create `lib/features/demos/media_picker_demo.dart`:

```dart
// 기능 목적: image_picker 패키지로 OS 이미지 선택 UI를 실행하고 선택 결과를 요약합니다.
// 사용하는 플러그인: image_picker.
// Android/iOS 권한 또는 설정 차이: Android는 버전에 따라 Photo Picker 또는 미디어 접근 정책, iOS는 NSPhotoLibraryUsageDescription 설정이 필요합니다.
// 참고 문서: https://pub.dev/packages/image_picker

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MediaPickerDemo extends StatefulWidget {
  const MediaPickerDemo({super.key});

  @override
  State<MediaPickerDemo> createState() => _MediaPickerDemoState();
}

class _MediaPickerDemoState extends State<MediaPickerDemo> {
  final ImagePicker _picker = ImagePicker();
  String _message = '이미지 선택을 실행하세요.';
  XFile? _selectedFile;
  bool _isPicking = false;

  Future<void> _pickImage() async {
    setState(() {
      _isPicking = true;
      _message = '이미지 선택 UI를 여는 중입니다.';
    });

    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedFile = file;
        _message = file == null ? '이미지 선택이 취소되었습니다.' : '이미지 선택 완료';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _message = '이미지 선택 실패: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = _selectedFile;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text('미디어 선택 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(_message),
            if (file != null) ...[
              const SizedBox(height: 12),
              Text('파일명: ${file.name}'),
              Text('경로: ${file.path}'),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isPicking ? null : _pickImage,
              icon: _isPicking
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_library_outlined),
              label: const Text('이미지 선택'),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Map the media picker demo in the registry**

In `lib/features/demos/demo_registry.dart`, import `media_picker_demo.dart` and add:

```dart
DemoType.mediaPicker => const MediaPickerDemo(),
```

- [ ] **Step 3: Run registry tests**

Run: `flutter test test/features/demos/demo_registry_test.dart`

Expected: FAIL only for share sheet mapping and planned copy.

---

### Task 7: Implement Share Sheet Demo and Planned Copy

**Files:**
- Create: `lib/features/demos/share_sheet_demo.dart`
- Modify: `lib/features/demos/demo_registry.dart`
- Test: `test/features/demos/demo_registry_test.dart`

- [ ] **Step 1: Create share sheet demo widget**

Create `lib/features/demos/share_sheet_demo.dart`:

```dart
// 기능 목적: share_plus 패키지로 OS 기본 공유 시트를 호출합니다.
// 사용하는 플러그인: share_plus.
// Android/iOS 권한 또는 설정 차이: 공유 시트 호출 자체에는 별도 권한이 필요하지 않습니다.
// 참고 문서: https://pub.dev/packages/share_plus

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareSheetDemo extends StatefulWidget {
  const ShareSheetDemo({super.key});

  @override
  State<ShareSheetDemo> createState() => _ShareSheetDemoState();
}

class _ShareSheetDemoState extends State<ShareSheetDemo> {
  String _message = '공유 시트를 실행하세요.';
  bool _isSharing = false;

  Future<void> _shareSampleText() async {
    setState(() {
      _isSharing = true;
      _message = '공유 시트를 여는 중입니다.';
    });

    try {
      final box = context.findRenderObject() as RenderBox?;
      await Share.share(
        'Flutter Mobile Feature Lab에서 공유한 샘플 텍스트입니다.',
        subject: 'Flutter Mobile Feature Lab',
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _message = '공유 시트를 열었습니다.';
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _message = '공유 시트 실행 실패: $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
        });
      }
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
            Text('공유 시트 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(_message),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isSharing ? null : _shareSampleText,
              icon: _isSharing
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.ios_share),
              label: const Text('공유 시트 열기'),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Map share sheet and update planned copy**

In `lib/features/demos/demo_registry.dart`, import `share_sheet_demo.dart`, add:

```dart
DemoType.shareSheet => const ShareSheetDemo(),
```

Change planned placeholder values to:

```dart
DemoType.planned => const _DemoPlaceholder(
  title: '이후 업데이트 예정',
  message: '아직 실행 데모는 제공하지 않습니다. 이후 업데이트에서 모바일 설정과 실행 흐름을 추가할 예정입니다.',
),
```

- [ ] **Step 3: Run registry tests**

Run: `flutter test test/features/demos/demo_registry_test.dart`

Expected: PASS.

- [ ] **Step 4: Commit demo widgets**

Run:

```powershell
git add lib/features/demos test/features/demos/demo_registry_test.dart
git commit -m "feat: add mobile feature demos"
```

Expected: Commit succeeds.

---

### Task 8: Add Native Platform Permissions

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml`
- Modify: `ios/Runner/Info.plist`

- [ ] **Step 1: Add Android location permissions**

In `android/app/src/main/AndroidManifest.xml`, add these permissions above `<application>`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

- [ ] **Step 2: Add iOS usage descriptions**

In `ios/Runner/Info.plist`, add these keys inside the top-level `<dict>`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>현재 위치 데모에서 위도와 경도를 조회하기 위해 위치 권한이 필요합니다.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>미디어 선택 데모에서 사용자가 고른 이미지를 표시하기 위해 사진 보관함 접근이 필요합니다.</string>
```

- [ ] **Step 3: Commit native permission changes**

Run:

```powershell
git add android/app/src/main/AndroidManifest.xml ios/Runner/Info.plist
git commit -m "chore: configure location and media permissions"
```

Expected: Commit succeeds.

---

### Task 9: Update Detail Tests and Run Full Verification

**Files:**
- Modify: `test/features/detail/feature_detail_screen_test.dart`

- [ ] **Step 1: Keep detail tests pointed at the ready location feature**

Confirm `test/features/detail/feature_detail_screen_test.dart` still uses:

```dart
final feature = LocalFeatureRepository().findById('location')!;
```

The expected permission tab text should remain:

```dart
expect(find.text('Location'), findsOneWidget);
```

- [ ] **Step 2: Run focused tests**

Run:

```powershell
flutter test test/data/local_feature_repository_test.dart test/features/demos/demo_registry_test.dart test/features/detail/feature_detail_screen_test.dart
```

Expected: PASS.

- [ ] **Step 3: Run all tests**

Run: `flutter test`

Expected: PASS.

- [ ] **Step 4: Run static analysis**

Run: `flutter analyze`

Expected: PASS with no issues.

- [ ] **Step 5: Commit verification adjustments**

If Step 1 required a test edit, run:

```powershell
git add test/features/detail/feature_detail_screen_test.dart
git commit -m "test: cover mobile feature detail state"
```

If Step 1 required no edit, skip this commit because there is no change to commit.

---

## Manual Verification

- Build and run the app on an Android device or emulator.
- Open `위치`, tap `현재 위치 조회`, and verify permission/service failure states or coordinates.
- Open `미디어 선택`, tap `이미지 선택`, and verify cancel and selected-file states.
- Open `공유 시트`, tap `공유 시트 열기`, and verify the OS share sheet appears.
- Open `딥링크` or another planned release feature and verify the demo area says `이후 업데이트 예정`.

---

## Self-Review

- Spec coverage: Tasks cover three ready demos, planned release features, metadata, permissions, tests, and manual native verification.
- Placeholder scan: The plan contains no unfinished-marker text or vague code steps.
- Type consistency: `DemoType.location`, `DemoType.mediaPicker`, and `DemoType.shareSheet` are introduced before repository and registry usage.
