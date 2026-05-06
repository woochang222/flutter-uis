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
