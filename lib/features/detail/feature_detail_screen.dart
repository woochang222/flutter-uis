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
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 360),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.55,
                child: TabBarView(
                  children: [
                    _OverviewTab(feature: feature),
                    _VersionsTab(feature: feature),
                    _PlatformTab(feature: feature),
                    _PermissionsTab(feature: feature),
                  ],
                ),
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
    return _ScrollableInfoSection(children: [Text(feature.description)]);
  }
}

class _VersionsTab extends StatelessWidget {
  const _VersionsTab({required this.feature});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    final versions = feature.versions;
    return _ScrollableInfoSection(
      children: [
        _InfoLine(
          label: 'Flutter SDK',
          value:
              versions.flutterSdk.recommended ??
              versions.flutterSdk.introduced ??
              '정보 없음',
        ),
        _InfoLine(
          label: 'Dart SDK',
          value:
              versions.dartSdk.recommended ??
              versions.dartSdk.introduced ??
              '정보 없음',
        ),
        _InfoLine(
          label: 'Plugin',
          value:
              versions.plugin.recommended ??
              versions.plugin.introduced ??
              '정보 없음',
        ),
        _InfoLine(
          label: 'Android',
          value:
              versions.android.introduced ??
              versions.android.recommended ??
              '정보 없음',
        ),
        _InfoLine(
          label: 'iOS',
          value: versions.ios.introduced ?? versions.ios.recommended ?? '정보 없음',
        ),
      ],
    );
  }
}

class _PlatformTab extends StatelessWidget {
  const _PlatformTab({required this.feature});

  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) {
    return _ScrollableInfoSection(
      children: [
        _InfoLine(
          label: 'Android',
          value: feature.platformSupport.android.minimumOs,
        ),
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
    return _ScrollableInfoSection(
      children: [
        for (final permission in feature.permissions)
          _InfoLine(label: permission.name, value: permission.reason),
      ],
    );
  }
}

class _ScrollableInfoSection extends StatelessWidget {
  const _ScrollableInfoSection({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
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
