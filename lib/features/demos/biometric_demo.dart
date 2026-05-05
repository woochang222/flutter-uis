// 기능 목적: local_auth 패키지로 기기 생체 인증 지원 여부를 확인하고 OS 인증 프롬프트를 실행합니다.
// 사용하는 플러그인: local_auth.
// Android/iOS 권한 또는 설정 차이: Android는 USE_BIOMETRIC 권한과 FragmentActivity 설정, iOS는 NSFaceIDUsageDescription이 필요하며 실제 설정은 Task 7에서 추가합니다.
// 참고 문서: https://pub.dev/packages/local_auth

import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class BiometricDemo extends StatefulWidget {
  const BiometricDemo({super.key});

  @override
  State<BiometricDemo> createState() => _BiometricDemoState();
}

class _BiometricDemoState extends State<BiometricDemo> {
  final LocalAuthentication _auth = LocalAuthentication();

  bool? _canCheckBiometrics;
  bool? _isDeviceSupported;
  List<BiometricType> _availableBiometrics = const [];
  String _message = '지원 확인을 실행하세요.';
  bool _isChecking = false;
  bool _isAuthenticating = false;

  Future<void> _checkSupport() async {
    setState(() {
      _isChecking = true;
      _message = '생체 인증 지원을 확인하는 중입니다.';
    });

    try {
      final canCheckBiometrics = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      final availableBiometrics = await _auth.getAvailableBiometrics();
      if (!mounted) {
        return;
      }

      setState(() {
        _canCheckBiometrics = canCheckBiometrics;
        _isDeviceSupported = isDeviceSupported;
        _availableBiometrics = availableBiometrics;
        _message = '지원 확인 완료';
      });
    } on LocalAuthException catch (error) {
      _handleError('지원 확인 실패: ${error.code.name}');
    } catch (error) {
      _handleError('지원 확인 실패: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _authenticate() async {
    setState(() {
      _isAuthenticating = true;
      _message = '인증 프롬프트를 실행하는 중입니다.';
    });

    try {
      final didAuthenticate = await _auth.authenticate(
        localizedReason: 'Flutter Mobile Feature Lab 데모 인증을 진행합니다.',
        biometricOnly: false,
        sensitiveTransaction: false,
      );
      if (!mounted) {
        return;
      }

      setState(() {
        _message = didAuthenticate ? '인증 성공' : '인증 실패 또는 취소';
      });
    } on LocalAuthException catch (error) {
      _handleError('인증 오류: ${error.code.name}');
    } catch (error) {
      _handleError('인증 오류: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isAuthenticating = false;
        });
      }
    }
  }

  void _handleError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _message = message;
    });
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
            Text('생체 인증 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _StatusLine(label: '생체 인증 하드웨어', value: _canCheckBiometrics),
            _StatusLine(label: '기기 인증 지원', value: _isDeviceSupported),
            const SizedBox(height: 8),
            Text('사용 가능한 생체 인증: ${_formatBiometrics()}'),
            const SizedBox(height: 12),
            Text(_message),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _isChecking ? null : _checkSupport,
                  icon: _isChecking
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.verified_user_outlined),
                  label: const Text('지원 확인'),
                ),
                OutlinedButton.icon(
                  onPressed: _isAuthenticating ? null : _authenticate,
                  icon: _isAuthenticating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.fingerprint),
                  label: const Text('인증 실행'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatBiometrics() {
    if (_availableBiometrics.isEmpty) {
      return '없음 또는 미확인';
    }

    return _availableBiometrics.map((type) => type.name).join(', ');
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.value});

  final String label;
  final bool? value;

  @override
  Widget build(BuildContext context) {
    final text = switch (value) {
      true => '지원',
      false => '미지원',
      null => '미확인',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text('$label: $text'),
    );
  }
}
