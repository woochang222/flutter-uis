// 기능 목적: sensors_plus 패키지의 가속도계 스트림을 구독해 x/y/z 움직임 값을 표시합니다.
// 사용하는 플러그인: sensors_plus.
// Android/iOS 권한 또는 설정 차이: 일반 가속도계 읽기는 별도 권한이 없지만 플랫폼별 센서 가용성은 기기와 OS 정책에 따라 다릅니다.
// 참고 문서: https://pub.dev/packages/sensors_plus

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
  String _message = '가속도계 스트림을 시작하는 중입니다.';
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _startStream();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _startStream() {
    _subscription?.cancel();
    setState(() {
      _event = null;
      _hasError = false;
      _message = '가속도계 스트림을 시작하는 중입니다.';
    });

    _subscription = accelerometerEventStream().listen(
      (event) {
        if (!mounted) {
          return;
        }

        setState(() {
          _event = event;
          _message = '가속도계 값을 수신 중입니다.';
        });
      },
      onError: (Object error) {
        if (!mounted) {
          return;
        }

        setState(() {
          _hasError = true;
          _message = '센서 스트림 오류: $error';
        });
      },
      cancelOnError: false,
    );
  }

  double _progressFor(double value) {
    return (value.abs() / 12).clamp(0, 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final event = _event;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text('센서 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Text(_message),
            const SizedBox(height: 12),
            _AxisValue(label: 'X', value: event?.x, progressFor: _progressFor),
            _AxisValue(label: 'Y', value: event?.y, progressFor: _progressFor),
            _AxisValue(label: 'Z', value: event?.z, progressFor: _progressFor),
            const SizedBox(height: 8),
            Text(
              event == null
                  ? '대기 중'
                  : '합성 가속도: ${math.sqrt(event.x * event.x + event.y * event.y + event.z * event.z).toStringAsFixed(2)} m/s2',
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _hasError ? _startStream : null,
              icon: const Icon(Icons.refresh),
              label: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AxisValue extends StatelessWidget {
  const _AxisValue({
    required this.label,
    required this.value,
    required this.progressFor,
  });

  final String label;
  final double? value;
  final double Function(double value) progressFor;

  @override
  Widget build(BuildContext context) {
    final resolvedValue = value ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ${resolvedValue.toStringAsFixed(2)} m/s2'),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: progressFor(resolvedValue)),
        ],
      ),
    );
  }
}
