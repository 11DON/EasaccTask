import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

//// WebView Page to Show Url
class Webview extends StatefulWidget {
  final String url;
  const Webview({required this.url, super.key});

  @override
  State<Webview> createState() => _WebviewState();
}

class _WebviewState extends State<Webview> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.url)),
      body: WebViewWidget(controller: _controller),
    );
  }
}
