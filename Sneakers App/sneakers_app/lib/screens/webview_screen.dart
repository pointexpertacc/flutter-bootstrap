import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({Key? key}) : super(key: key);

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        (NavigationRequest request) {
          // Allow navigation within pointexpert.in domain only
          if (request.url.startsWith('https://pointexpert.in/')) {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
      )
      ..addJavaScriptChannel(
        'FlutterChannel',
        onMessageReceived: (JavaScriptMessage message) {
          _handleMessageFromReact(message.message);
        },
      )
      ..onWebResourceError: (WebResourceError error) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
      ..onPageStarted: (String url) {
        setState(() {
          _isLoading = true;
          _hasError = false;
        });
      }
      ..onPageFinished: (String url) {
        setState(() {
          _isLoading = false;
        });
      }
      ..loadRequest(Uri.parse('https://pointexpert.in/ds/view-plan'));
  }

  void _handleMessageFromReact(String message) {
    try {
      final data = jsonDecode(message);
      
      if (data['action'] == 'navigationStackEmpty') {
        // React SPA is done, return to Flutter
        Navigator.of(context).pop();
      }
    } catch (e) {
      // Handle JSON parsing errors
      print('Error parsing message from React: $e');
    }
  }

  Widget _buildErrorScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to load Point Expert',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your internet connection',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _hasError = false;
                  _isLoading = true;
                });
                _controller.reload();
              },
              child: const Text('Retry'),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return _buildErrorScreen();
    }

    return Scaffold(
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}