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
