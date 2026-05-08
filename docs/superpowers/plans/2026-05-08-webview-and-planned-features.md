# WebView and Planned Features Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add one working WebView demo and expand the planned mobile feature catalog.

**Architecture:** Keep the existing metadata-driven Flutter structure. Add `DemoType.webView`, one focused `WebViewDemo` widget, and repository metadata for both the ready webview feature and planned roadmap items.

**Tech Stack:** Flutter, Dart, `webview_flutter`, `flutter_test`.

---

## File Structure

- Modify `pubspec.yaml`: add `webview_flutter`.
- Modify `pubspec.lock`: update resolved dependency graph.
- Modify `lib/models/feature_spec.dart`: add `webView` to `DemoType`.
- Modify `lib/data/local_feature_repository.dart`: add ready webview metadata and planned feature metadata.
- Create `lib/features/demos/webview_demo.dart`: WebView controller, loading progress, navigation controls, and error copy.
- Modify `lib/features/demos/demo_registry.dart`: map `DemoType.webView` to `WebViewDemo`.
- Modify `android/app/src/main/AndroidManifest.xml`: add `android.permission.INTERNET`.
- Modify `test/data/local_feature_repository_test.dart`: assert webview ready inventory and planned roadmap inventory.
- Modify `test/features/demos/demo_registry_test.dart`: assert webview demo renders.

---

### Task 1: Add Failing Metadata Tests

**Files:**
- Modify: `test/data/local_feature_repository_test.dart`
- Later modify: `lib/models/feature_spec.dart`
- Later modify: `lib/data/local_feature_repository.dart`

- [ ] **Step 1: Update metadata test expectations**

Change the first test name and expectations to:

```dart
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
```

In the `findById returns matching feature or null` test, add:

```dart
expect(repository.findById('webview')?.demoType, DemoType.webView);
```

- [ ] **Step 2: Run metadata tests and verify RED**

Run: `flutter test test/data/local_feature_repository_test.dart`

Expected: FAIL because `DemoType.webView` does not exist and repository metadata has not been expanded.

---

### Task 2: Add Failing Registry Test

**Files:**
- Modify: `test/features/demos/demo_registry_test.dart`
- Later create: `lib/features/demos/webview_demo.dart`
- Later modify: `lib/features/demos/demo_registry.dart`

- [ ] **Step 1: Add webview registry test**

Add this test before the planned release copy test:

```dart
testWidgets('registry renders webview demo', (tester) async {
  final feature = LocalFeatureRepository().findById('webview')!;

  await tester.pumpWidget(MaterialApp(home: DemoRegistry(feature: feature)));

  expect(find.text('웹뷰 데모'), findsOneWidget);
  expect(find.text('새로고침'), findsOneWidget);
});
```

- [ ] **Step 2: Run registry tests and verify RED**

Run: `flutter test test/features/demos/demo_registry_test.dart`

Expected: FAIL because repository lookup for `webview` returns null or `DemoType.webView` is not mapped yet.

---

### Task 3: Add Dependency

**Files:**
- Modify: `pubspec.yaml`
- Modify: `pubspec.lock`

- [ ] **Step 1: Add WebView package**

Run: `flutter pub add webview_flutter`

Expected: `pubspec.yaml` contains `webview_flutter` and `pubspec.lock` is updated.

- [ ] **Step 2: Resolve dependencies**

Run: `flutter pub get`

Expected: dependency resolution completes successfully.

---

### Task 4: Implement Metadata

**Files:**
- Modify: `lib/models/feature_spec.dart`
- Modify: `lib/data/local_feature_repository.dart`
- Test: `test/data/local_feature_repository_test.dart`

- [ ] **Step 1: Add enum value**

Change:

```dart
enum DemoType { camera, sensor, biometric, location, mediaPicker, shareSheet, planned }
```

to:

```dart
enum DemoType {
  camera,
  sensor,
  biometric,
  location,
  mediaPicker,
  shareSheet,
  webView,
  planned,
}
```

- [ ] **Step 2: Add ready webview metadata**

Add a `FeatureSpec` to `_features`:

```dart
FeatureSpec(
  id: 'webview',
  name: '웹뷰',
  category: 'Web',
  summary: '앱 내부에서 웹 페이지를 로드하고 탐색합니다.',
  description: 'webview_flutter로 HTTPS 페이지를 표시하고 뒤로가기, 앞으로가기, 새로고침을 시연합니다.',
  demoType: DemoType.webView,
  implementationStatus: ImplementationStatus.ready,
  plugin: PluginInfo(
    name: 'webview_flutter',
    packageUrl: 'https://pub.dev/packages/webview_flutter',
  ),
  versions: FeatureVersions(
    flutterSdk: VersionInfo(recommended: 'pub.dev webview_flutter 요구사항 확인 필요'),
    dartSdk: VersionInfo(recommended: '현재 Flutter SDK의 Dart 버전 사용'),
    plugin: VersionInfo(recommended: 'flutter pub add webview_flutter로 확인한 최신 호환 버전'),
    android: VersionInfo(introduced: 'Android WebView 지원'),
    ios: VersionInfo(introduced: 'iOS WKWebView 지원'),
  ),
  platformSupport: PlatformSupport(
    android: PlatformSupportEntry(
      supported: true,
      minimumOs: '패키지 요구사항 기준',
      requiresPermission: true,
      setupNotes: ['AndroidManifest.xml에 INTERNET 권한을 선언합니다.'],
      limitations: ['기기 WebView 구현과 네트워크 상태에 따라 로드 결과가 달라질 수 있습니다.'],
    ),
    ios: PlatformSupportEntry(
      supported: true,
      minimumOs: '패키지 요구사항 기준',
      requiresPermission: false,
      setupNotes: ['HTTPS 페이지를 사용하면 별도 ATS 예외가 필요하지 않습니다.'],
      limitations: ['일부 웹 기능은 WKWebView 정책과 사이트 보안 설정의 영향을 받습니다.'],
    ),
  ),
  permissions: [
    PermissionInfo(
      name: 'Internet',
      android: 'android.permission.INTERNET',
      ios: '권한 선언 없음',
      reason: '웹 페이지를 네트워크로 로드하기 위해 필요합니다.',
    ),
  ],
  docsLinks: [
    DocumentationLink(
      label: 'webview_flutter package',
      url: 'https://pub.dev/packages/webview_flutter',
      sourceType: DocumentationSourceType.pubDev,
    ),
  ],
),
```

- [ ] **Step 3: Add planned feature metadata**

Add `FeatureSpec` entries with ids `in-app-purchase`, `file-download`, `nfc`, `bluetooth`, `app-settings`, `map`, and `qr-barcode-scan`. Each entry uses `DemoType.planned`, `ImplementationStatus.planned`, non-empty version recommendations, Android/iOS support entries, one permission entry, and one documentation link.

- [ ] **Step 4: Run metadata tests and verify GREEN**

Run: `flutter test test/data/local_feature_repository_test.dart`

Expected: PASS.

---

### Task 5: Implement WebView Demo

**Files:**
- Create: `lib/features/demos/webview_demo.dart`
- Modify: `lib/features/demos/demo_registry.dart`
- Test: `test/features/demos/demo_registry_test.dart`

- [ ] **Step 1: Create WebView demo widget**

Create `lib/features/demos/webview_demo.dart` with a stateful widget that:

```dart
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewDemo extends StatefulWidget {
  const WebViewDemo({super.key});

  @override
  State<WebViewDemo> createState() => _WebViewDemoState();
}
```

The state owns a `WebViewController`, progress integer, error message, and navigation booleans. It loads `https://flutter.dev`, enables unrestricted JavaScript for common web pages, updates progress in `NavigationDelegate`, and renders `웹뷰 데모`, `뒤로`, `앞으로`, and `새로고침`.

- [ ] **Step 2: Map webview in registry**

Import `webview_demo.dart` and add:

```dart
DemoType.webView => const WebViewDemo(),
```

- [ ] **Step 3: Run registry tests and verify GREEN**

Run: `flutter test test/features/demos/demo_registry_test.dart`

Expected: PASS.

---

### Task 6: Add Android Internet Permission

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml`

- [ ] **Step 1: Add permission**

Add this above `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

- [ ] **Step 2: Run metadata and registry tests**

Run: `flutter test test/data/local_feature_repository_test.dart test/features/demos/demo_registry_test.dart`

Expected: PASS.

---

### Task 7: Full Verification

**Files:**
- Verify all changed files.

- [ ] **Step 1: Run all tests**

Run: `flutter test`

Expected: PASS.

- [ ] **Step 2: Run static analysis**

Run: `flutter analyze`

Expected: PASS with no issues.

- [ ] **Step 3: Review git diff**

Run: `git diff --stat`

Expected: only webview/planned feature files, tests, dependency files, Android manifest, and plan docs changed.

---

## Manual Verification

- Run the app on Android or iOS.
- Open `웹뷰`, verify the page starts loading.
- Tap `새로고침`, verify loading progress changes.
- Navigate within the page if possible, then verify `뒤로` and `앞으로` enable correctly.
- Open a planned item such as `NFC`, verify the demo area says `이후 업데이트 예정`.

---

## Self-Review

- Spec coverage: Tasks cover the ready webview feature, planned feature expansion, metadata, demo registry, Android internet permission, tests, and analysis.
- Placeholder scan: The plan avoids unfinished markers and gives exact commands and expected outcomes.
- Type consistency: `DemoType.webView`, `id: 'webview'`, and registry test lookup use the same names throughout.
