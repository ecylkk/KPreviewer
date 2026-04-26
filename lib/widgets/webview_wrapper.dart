import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../models/device_profile.dart';

class WebViewWrapper extends StatefulWidget {
  final DeviceProfile deviceProfile;
  final String? url;
  final String? htmlContent;

  const WebViewWrapper({
    super.key,
    required this.deviceProfile,
    this.url,
    this.htmlContent,
  }) : assert(url != null || htmlContent != null, 'Either url or htmlContent must be provided');

  @override
  State<WebViewWrapper> createState() => _WebViewWrapperState();
}

class _WebViewWrapperState extends State<WebViewWrapper> {
  InAppWebViewController? _webViewController;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void didUpdateWidget(WebViewWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Reload content when device profile changes
    if (oldWidget.deviceProfile.id != widget.deviceProfile.id) {
      _loadContent();
    }
    
    // Reload content when URL or HTML changes
    if (oldWidget.url != widget.url || oldWidget.htmlContent != widget.htmlContent) {
      _loadContent();
    }
  }

  Future<void> _loadContent() async {
    if (_webViewController == null) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (widget.htmlContent != null) {
        final processedHtml = _processHtmlContent(widget.htmlContent!);
        await _webViewController!.loadData(
          data: processedHtml,
          mimeType: 'text/html',
          encoding: 'utf-8',
        );
      } else if (widget.url != null) {
        await _webViewController!.loadUrl(urlRequest: URLRequest(url: WebUri(widget.url!)));
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load content: $e';
        _isLoading = false;
      });
    }
  }

  String _processHtmlContent(String html) {
    // Ensure HTML has proper structure
    String processedHtml = html.trim();
    
    // Add DOCTYPE and basic HTML structure if missing
    if (!processedHtml.startsWith('<!DOCTYPE')) {
      processedHtml = '<!DOCTYPE html>\n$processedHtml';
    }
    
    if (!processedHtml.contains('<html')) {
      processedHtml = '<html><head>${widget.deviceProfile.viewportMeta}</head><body>$processedHtml</body></html>';
    } else {
      // Inject viewport meta tag if not present
      if (!processedHtml.contains('name="viewport"')) {
        processedHtml = processedHtml.replaceFirst(
          '<head>',
          '<head>${widget.deviceProfile.viewportMeta}',
        );
      }
    }
    
    // Add basic styling for better preview
    const String baseStyles = '''
    <style>
      body {
        margin: 0;
        padding: 16px;
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
        line-height: 1.6;
        color: #333;
        background: #fff;
      }
      * {
        box-sizing: border-box;
      }
      img {
        max-width: 100%;
        height: auto;
      }
      table {
        border-collapse: collapse;
        width: 100%;
      }
      th, td {
        border: 1px solid #ddd;
        padding: 8px;
        text-align: left;
      }
    </style>
    ''';
    
    processedHtml = processedHtml.replaceFirst(
      '</head>',
      '$baseStyles</head>',
    );
    
    return processedHtml;
  }

  Widget _buildWebContent() {
    if (widget.url != null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text(
              'URL loading is not supported on web platform',
              style: TextStyle(fontSize: 16, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Please use HTML mode for web preview',
              style: TextStyle(fontSize: 14, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    
    // For web, use a simple iframe approach
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.white,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        widget.htmlContent ?? 'No HTML content',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InAppWebViewSettings _getWebViewSettings() {
    return InAppWebViewSettings(
      // Performance optimizations for 4K rendering
      hardwareAcceleration: true,
      cacheEnabled: true,
      clearCache: false,
      
      // Viewport and scaling
      useShouldOverrideUrlLoading: true,
      useOnLoadResource: true,
      
      // Security and features
      javaScriptEnabled: true,
      domStorageEnabled: true,
      databaseEnabled: true,
      allowFileAccessFromFileURLs: true,
      allowUniversalAccessFromFileURLs: true,
      
      // User agent
      userAgent: widget.deviceProfile.userAgent,
      
      // Zoom and interaction
      supportZoom: true,
      builtInZoomControls: false, // We handle zoom ourselves
      displayZoomControls: false,
      
            
      // Background
      transparentBackground: false,
      
      // Media playback
      mediaPlaybackRequiresUserGesture: false,
      allowsInlineMediaPlayback: true,
      
          );
  }

  @override
  Widget build(BuildContext context) {
    // Use different approach for web platform
    if (kIsWeb) {
      return _buildWebContent();
    }
    
    return Container(
      color: Colors.white,
      child: Stack(
        children: [
          InAppWebView(
            initialSettings: _getWebViewSettings(),
            onWebViewCreated: (controller) {
              _webViewController = controller;
              _loadContent();
            },
            onLoadStart: (controller, url) {
              setState(() {
                _isLoading = true;
                _errorMessage = null;
              });
            },
            onLoadStop: (controller, url) async {
              setState(() {
                _isLoading = false;
              });
            },
            onReceivedError: (controller, request, error) {
              setState(() {
                _isLoading = false;
                _errorMessage = error.description;
              });
            },
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              return NavigationActionPolicy.ALLOW;
            },
          ),
          
          // Loading indicator
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          
          // Error display
          if (_errorMessage != null)
            Center(
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 8),
                    Text(
                      'Error',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _errorMessage!,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
