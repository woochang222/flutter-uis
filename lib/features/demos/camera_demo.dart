// 기능 목적: camera 패키지로 기기 카메라 목록을 조회하고 미리보기 및 사진 촬영 흐름을 보여줍니다.
// 사용하는 플러그인: camera.
// Android/iOS 권한 또는 설정 차이: Android는 CAMERA 권한, iOS는 NSCameraUsageDescription이 필요하며 실제 설정은 Task 7에서 추가합니다.
// 참고 문서: https://pub.dev/packages/camera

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
  String? _lastCapturePath;
  bool _isInitializing = true;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _isInitializing = true;
      _message = '카메라를 초기화하는 중입니다.';
      _lastCapturePath = null;
    });

    try {
      final cameras = await availableCameras();
      if (!mounted) {
        return;
      }

      if (cameras.isEmpty) {
        setState(() {
          _isInitializing = false;
          _message = '사용 가능한 카메라가 없습니다.';
        });
        return;
      }

      final previousController = _controller;
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      _controller = controller;
      await previousController?.dispose();
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _isInitializing = false;
        _message = '카메라 준비 완료';
      });
    } on CameraException catch (error) {
      _handleInitializationError('${error.code}: ${error.description}');
    } catch (error) {
      _handleInitializationError(error.toString());
    }
  }

  void _handleInitializationError(String detail) {
    if (!mounted) {
      return;
    }

    setState(() {
      _isInitializing = false;
      _message = '카메라 초기화 실패: $detail';
    });
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }

    setState(() {
      _isCapturing = true;
      _message = '사진을 촬영하는 중입니다.';
    });

    try {
      final file = await controller.takePicture();
      if (!mounted) {
        return;
      }

      setState(() {
        _lastCapturePath = file.path;
        _message = '사진 촬영 완료';
      });
    } on CameraException catch (error) {
      _handleCaptureError('${error.code}: ${error.description}');
    } catch (error) {
      _handleCaptureError(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  void _handleCaptureError(String detail) {
    if (!mounted) {
      return;
    }

    setState(() {
      _message = '촬영 실패: $detail';
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final isReady = controller != null && controller.value.isInitialized;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text('카메라 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            AspectRatio(
              aspectRatio: 16 / 9,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: isReady
                      ? CameraPreview(controller)
                      : Center(
                          child: _isInitializing
                              ? const CircularProgressIndicator()
                              : const Icon(Icons.camera_alt_outlined),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(_message),
            if (_lastCapturePath != null) ...[
              const SizedBox(height: 8),
              Text('마지막 촬영 경로: $_lastCapturePath'),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: isReady && !_isCapturing ? _capture : null,
                  icon: _isCapturing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.camera),
                  label: Text(_isCapturing ? '촬영 중' : '촬영'),
                ),
                OutlinedButton.icon(
                  onPressed: _isInitializing ? null : _initializeCamera,
                  icon: const Icon(Icons.refresh),
                  label: const Text('다시 시도'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
