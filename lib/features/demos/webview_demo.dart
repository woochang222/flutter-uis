import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

class WebViewDemo extends StatefulWidget {
  const WebViewDemo({super.key});

  @override
  State<WebViewDemo> createState() => _WebViewDemoState();
}

class _WebViewDemoState extends State<WebViewDemo> {
  static const _desktopViewportWidth = 1024.0;
  static const _desktopViewportHeight = 768.0;
  static final Uri _initialUrl = Uri.parse(
    'https://todolist-frontend-liard.vercel.app',
  );
  static const _desktopUserAgent =
      'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

  WebViewController? _controller;
  late final TextEditingController _urlController;
  var _currentUrl = _initialUrl;
  var _desktopMode = true;
  var _progress = 0;
  var _canGoBack = false;
  var _canGoForward = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: _initialUrl.toString());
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
              if (error.isForMainFrame == false) {
                return;
              }
              if (!mounted) {
                return;
              }
              setState(() {
                _errorMessage = '페이지 로드 실패: ${error.description}';
              });
            },
          ),
        )
        ..setUserAgent(_desktopUserAgent)
        ..loadRequest(_initialUrl);

      _configureAndroidViewport(controller, desktopMode: true);
      _controller = controller;
    } catch (_) {
      _errorMessage = '이 실행 환경에서는 네이티브 웹뷰를 사용할 수 없습니다.';
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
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

  Future<void> _setDesktopMode(bool enabled) async {
    final controller = _controller;
    if (controller == null) {
      return;
    }

    setState(() {
      _desktopMode = enabled;
      _progress = 0;
      _errorMessage = null;
    });
    await controller.setUserAgent(enabled ? _desktopUserAgent : null);
    await _configureAndroidViewport(controller, desktopMode: enabled);
    await controller.reload();
    await _refreshNavigationState();
  }

  Future<void> _configureAndroidViewport(
    WebViewController controller, {
    required bool desktopMode,
  }) async {
    final platformController = controller.platform;
    if (platformController is! AndroidWebViewController) {
      return;
    }

    await platformController.setUseWideViewPort(desktopMode);
  }

  Future<void> _loadEnteredUrl() async {
    final controller = _controller;
    if (controller == null) {
      return;
    }

    final uri = _parseUrl(_urlController.text);
    if (uri == null) {
      setState(() {
        _errorMessage = 'http 또는 https URL을 입력하세요.';
      });
      return;
    }

    setState(() {
      _currentUrl = uri;
      _progress = 0;
      _canGoBack = false;
      _canGoForward = false;
      _errorMessage = null;
    });
    await controller.loadRequest(uri);
    await _refreshNavigationState();
  }

  Uri? _parseUrl(String value) {
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return null;
    }

    if (uri.scheme != 'http' && uri.scheme != 'https') {
      return null;
    }

    return uri;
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
            Text(_currentUrl.toString()),
            const SizedBox(height: 12),
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: '페이지 URL',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _loadEnteredUrl(),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('데스크톱 모드'),
              subtitle: const Text('1024 x 768 데스크톱 화면을 맞춰 보여줍니다.'),
              value: _desktopMode,
              onChanged: controller == null ? null : _setDesktopMode,
            ),
            const SizedBox(height: 12),
            if (controller == null)
              _UnavailableWebView(message: errorMessage)
            else ...[
              LinearProgressIndicator(value: _progress / 100),
              const SizedBox(height: 12),
              _WebViewFrame(
                controller: controller,
                desktopMode: _desktopMode,
                desktopWidth: _desktopViewportWidth,
                desktopHeight: _desktopViewportHeight,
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
                FilledButton.icon(
                  onPressed: controller == null ? null : _loadEnteredUrl,
                  icon: const Icon(Icons.open_in_browser),
                  label: const Text('열기'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WebViewFrame extends StatelessWidget {
  const _WebViewFrame({
    required this.controller,
    required this.desktopMode,
    required this.desktopWidth,
    required this.desktopHeight,
  });

  final WebViewController controller;
  final bool desktopMode;
  final double desktopWidth;
  final double desktopHeight;

  @override
  Widget build(BuildContext context) {
    if (!desktopMode) {
      return SizedBox(
        height: 360,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: WebViewWidget(controller: controller),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final height = width * desktopHeight / desktopWidth;

        return SizedBox(
          width: width,
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: FittedBox(
              alignment: Alignment.topLeft,
              fit: BoxFit.contain,
              child: SizedBox(
                width: desktopWidth,
                height: desktopHeight,
                child: WebViewWidget(controller: controller),
              ),
            ),
          ),
        );
      },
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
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
      ),
    );
  }
}
