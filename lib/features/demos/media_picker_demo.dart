// 기능 목적: image_picker 패키지로 갤러리 이미지를 선택하고 결과 경로를 표시합니다.
// 사용하는 플러그인: image_picker.
// Android/iOS 권한 또는 설정 차이: Android Photo Picker 또는 플랫폼별 사진 접근 정책을 따릅니다.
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

  String _message = '선택된 이미지가 없습니다.';
  XFile? _selectedFile;
  bool _isPicking = false;

  Future<void> _pickImage() async {
    setState(() {
      _isPicking = true;
      _message = '이미지를 선택하는 중입니다.';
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
      _setFailure('이미지 선택 실패: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });
      }
    }
  }

  void _setFailure(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _selectedFile = null;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedFile = _selectedFile;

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
            if (selectedFile != null) ...[
              const SizedBox(height: 8),
              Text('파일 이름: ${selectedFile.name}'),
              Text('파일 경로: ${selectedFile.path}'),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isPicking ? null : _pickImage,
              icon: _isPicking
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_library),
              label: Text(_isPicking ? '선택 중' : '이미지 선택'),
            ),
          ],
        ),
      ),
    );
  }
}
