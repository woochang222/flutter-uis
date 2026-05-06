// 기능 목적: share_plus 패키지로 샘플 텍스트를 OS 공유 시트에 전달합니다.
// 사용하는 플러그인: share_plus.
// Android/iOS 권한 또는 설정 차이: 별도 권한은 필요 없지만 iPad는 popover origin이 필요합니다.
// 참고 문서: https://pub.dev/packages/share_plus

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class ShareSheetDemo extends StatefulWidget {
  const ShareSheetDemo({super.key});

  @override
  State<ShareSheetDemo> createState() => _ShareSheetDemoState();
}

class _ShareSheetDemoState extends State<ShareSheetDemo> {
  static const _sampleText = 'Flutter 모바일 기능 랩에서 share_plus 공유 시트를 테스트합니다.';

  String _message = '공유 시트를 열어 샘플 텍스트를 전달하세요.';
  bool _isSharing = false;

  Future<void> _openShareSheet() async {
    setState(() {
      _isSharing = true;
      _message = '공유 시트를 여는 중입니다.';
    });

    try {
      final box = context.findRenderObject() as RenderBox?;
      final result = await SharePlus.instance.share(
        ShareParams(
          text: _sampleText,
          subject: 'Flutter 모바일 기능 랩',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _message = switch (result.status) {
          ShareResultStatus.success => '공유 작업이 선택되었습니다.',
          ShareResultStatus.dismissed => '공유 시트가 닫혔습니다.',
          ShareResultStatus.unavailable => '공유 결과를 확인할 수 없습니다.',
        };
      });
    } catch (error) {
      _setFailure('공유 시트 실행 실패: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSharing = false;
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
            const SizedBox(height: 8),
            const Text('공유 텍스트: $_sampleText'),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _isSharing ? null : _openShareSheet,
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
