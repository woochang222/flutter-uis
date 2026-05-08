import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewDemo extends StatefulWidget {
  const WebViewDemo({super.key});

  @override
  State<WebViewDemo> createState() => _WebViewDemoState();
}

class _WebViewDemoState extends State<WebViewDemo> {
  static final Uri _initialUrl = Uri.parse('https://flutter.dev');

  WebViewController? _controller;
  var _progress = 0;
  var _canGoBack = false;
  var _canGoForward = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (progress) {
              if (!mounted) {
                return;
              }
              setState(() {
                _progress = progress;
              });
            },
            onPageStarted: (_) {
              if (!mounted) {
                return;
              }
              setState(() {
                _errorMessage = null;
              });
            },
            onPageFinished: (_) => _refreshNavigationState(),
            onWebResourceError: (error) {
              if (!mounted) {
                return;
              }
              setState(() {
                _errorMessage = '페이지 로드 실패: ${error.description}';
              });
            },
          ),
        )
        ..loadRequest(_initialUrl);

      _controller = controller;
    } catch (_) {
      _errorMessage = '이 실행 환경에서는 네이티브 웹뷰를 사용할 수 없습니다.';
    }
  }

  Future<void> _refreshNavigationState() async {
    final controller = _controller;
    if (controller == null || !mounted) {
      return;
    }

    final canGoBack = await controller.canGoBack();
    final canGoForward = await controller.canGoForward();
    if (!mounted) {
      return;
    }

    setState(() {
      _canGoBack = canGoBack;
      _canGoForward = canGoForward;
    });
  }

  Future<void> _goBack() async {
    final controller = _controller;
    if (controller == null || !_canGoBack) {
      return;
    }

    await controller.goBack();
    await _refreshNavigationState();
  }

  Future<void> _goForward() async {
    final controller = _controller;
    if (controller == null || !_canGoForward) {
      return;
    }

    await controller.goForward();
    await _refreshNavigationState();
  }

  Future<void> _reload() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }

    setState(() {
      _errorMessage = null;
    });
    await controller.reload();
    await _refreshNavigationState();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final errorMessage = _errorMessage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('데모', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Text('웹뷰 데모', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_initialUrl.toString()),
            const SizedBox(height: 12),
            if (controller == null)
              _UnavailableWebView(message: errorMessage)
            else ...[
              LinearProgressIndicator(value: _progress / 100),
              const SizedBox(height: 12),
              SizedBox(
                height: 320,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: WebViewWidget(controller: controller),
                ),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  errorMessage,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _canGoBack ? _goBack : null,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('뒤로'),
                ),
                OutlinedButton.icon(
                  onPressed: _canGoForward ? _goForward : null,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('앞으로'),
                ),
                FilledButton.icon(
                  onPressed: controller == null ? null : _reload,
                  icon: const Icon(Icons.refresh),
                  label: const Text('새로고침'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableWebView extends StatelessWidget {
  const _UnavailableWebView({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(
        height: 160,
        width: double.infinity,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(message ?? '웹뷰를 준비하는 중입니다.'),
          ),
        ),
      ),
    );
  }
}
