import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

class FlutterAnimatedSVGPlayer extends StatefulWidget {
  final String svgUrl;
  final bool autoPlay;
  final Color? color;
  final Widget errorWidget;

  const FlutterAnimatedSVGPlayer({
    super.key,
    required this.svgUrl,
    required this.errorWidget,
    required this.autoPlay,
    this.color,
  });

  @override
  State<FlutterAnimatedSVGPlayer> createState() => _FlutterAnimatedSVGPlayerState();
}

class _FlutterAnimatedSVGPlayerState extends State<FlutterAnimatedSVGPlayer> {
  late final WebViewController controller;
  bool _isLoading = true;
  bool _hasError = false;
  String? _svgContent;

  @override
  void initState() {
    super.initState();
    _initializeWebViewController();
    _loadSvgContent();
  }

  void _initializeWebViewController() {
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(widget.color ?? Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => setState(() => _isLoading = false),
          onWebResourceError: (_) => _setError(),
        ),
      );
  }

  Future<void> _loadSvgContent() async {
    try {
      final response = await http.get(Uri.parse(widget.svgUrl));
      if (response.statusCode == 200) {
        _svgContent = response.body;
        _loadSvgIntoWebView();
      } else {
        _setError();
      }
    } catch (_) {
      _setError();
    }
  }

  void _setError() {
    setState(() {
      _hasError = true;
      _isLoading = false;
    });
  }

  void _loadSvgIntoWebView() {
    final htmlContent = '''
      <html lang="en">
        <head>
        <title>Animated SVG </title>
          <meta name="viewport" content="width=device-width, initial-scale=1.0">
          <style>
            body { margin: 0; background: ${_colorToCss(widget.color)}; }
          </style>
        </head>
        <body>
          $_svgContent
          <script>
            document.addEventListener('DOMContentLoaded', function() {
              if (!${widget.autoPlay}) {
                const svg = document.querySelector('svg');
                if (svg && svg.pauseAnimations) {
                  svg.pauseAnimations();
                }
                const style = document.createElement('style');
                style.textContent = '* { animation-play-state: paused !important; }';
                document.head.appendChild(style);
              }
            });
          </script>
        </body>
      </html>
    ''';

    controller.loadHtmlString(htmlContent);
  }

  String _colorToCss(Color? color) {
    if (color == null) return 'transparent';
    return 'rgb(${color.red}, ${color.green}, ${color.blue})';
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return widget.errorWidget;

    return AbsorbPointer(
      child: SizedBox(
        child: Stack(
          children: [
            WebViewWidget(controller: controller),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
