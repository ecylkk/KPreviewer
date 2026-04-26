import 'package:flutter/foundation.dart';
import '../models/device_profile.dart';

class PreviewProvider extends ChangeNotifier {
  DeviceProfile _currentDevice = DeviceProfile.presets[0]; // Start with Mobile
  String? _url;
  String _htmlContent = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Welcome to KPreviewer</title>
</head>
<body>
    <h1>Welcome to KPreviewer</h1>
    <p>Your Universal HTML Previewer</p>
    <p>Select a device profile and start previewing your HTML content or URLs.</p>
    
    <h2>Features:</h2>
    <ul>
        <li>Multiple device profiles (Mobile, Tablet, Laptop, 4K Monitor)</li>
        <li>Responsive scaling with pinch-to-zoom</li>
        <li>Real-time HTML editing</li>
        <li>Desktop/mobile User-Agent switching</li>
    </ul>
    
    <h2>Sample Content:</h2>
    <div style="background: linear-gradient(45deg, #667eea 0%, #764ba2 100%); color: white; padding: 20px; border-radius: 8px; margin: 20px 0;">
        <h3>Gradient Box</h3>
        <p>This demonstrates CSS styling capabilities.</p>
    </div>
    
    <table style="width: 100%; border-collapse: collapse; margin: 20px 0;">
        <tr style="background: #f5f5f5;">
            <th style="padding: 12px; text-align: left; border: 1px solid #ddd;">Device</th>
            <th style="padding: 12px; text-align: left; border: 1px solid #ddd;">Resolution</th>
            <th style="padding: 12px; text-align: left; border: 1px solid #ddd;">User-Agent</th>
        </tr>
        <tr>
            <td style="padding: 12px; border: 1px solid #ddd;">Mobile</td>
            <td style="padding: 12px; border: 1px solid #ddd;">390×844</td>
            <td style="padding: 12px; border: 1px solid #ddd;">iOS Safari</td>
        </tr>
        <tr style="background: #f9f9f9;">
            <td style="padding: 12px; border: 1px solid #ddd;">Tablet</td>
            <td style="padding: 12px; border: 1px solid #ddd;">820×1180</td>
            <td style="padding: 12px; border: 1px solid #ddd;">iPad Safari</td>
        </tr>
        <tr>
            <td style="padding: 12px; border: 1px solid #ddd;">Laptop</td>
            <td style="padding: 12px; border: 1px solid #ddd;">1440×900</td>
            <td style="padding: 12px; border: 1px solid #ddd;">Chrome Desktop</td>
        </tr>
        <tr style="background: #f9f9f9;">
            <td style="padding: 12px; border: 1px solid #ddd;">32" Monitor</td>
            <td style="padding: 12px; border: 1px solid #ddd;">3840×2160</td>
            <td style="padding: 12px; border: 1px solid #ddd;">Chrome Desktop</td>
        </tr>
    </table>
</body>
</html>
''';
  bool _isEditingUrl = false;
  String _urlInput = '';

  // Getters
  DeviceProfile get currentDevice => _currentDevice;
  String? get url => _url;
  String get htmlContent => _htmlContent;
  bool get isEditingUrl => _isEditingUrl;
  String get urlInput => _urlInput;
  bool get hasUrl => _url != null && _url!.isNotEmpty;

  // Setters
  void setDevice(DeviceProfile device) {
    if (_currentDevice.id != device.id) {
      _currentDevice = device;
      notifyListeners();
    }
  }

  void setUrl(String? url) {
    if (url != null && url.isNotEmpty) {
      // Validate URL format
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }
      _url = url;
      _urlInput = url;
      notifyListeners();
    } else {
      _url = null;
      _urlInput = '';
      notifyListeners();
    }
  }

  void setHtmlContent(String content) {
    _htmlContent = content;
    notifyListeners();
  }

  void toggleEditMode() {
    _isEditingUrl = !_isEditingUrl;
    if (_isEditingUrl) {
      _urlInput = _url ?? '';
    }
    notifyListeners();
  }

  void setUrlInput(String input) {
    _urlInput = input;
    notifyListeners();
  }

  void loadUrlFromInput() {
    if (_urlInput.isNotEmpty) {
      setUrl(_urlInput);
    }
    _isEditingUrl = false;
    notifyListeners();
  }

  void cancelUrlEdit() {
    _isEditingUrl = false;
    _urlInput = _url ?? '';
    notifyListeners();
  }

  void clearUrl() {
    _url = null;
    _urlInput = '';
    _isEditingUrl = false;
    notifyListeners();
  }

  void resetToDefault() {
    _currentDevice = DeviceProfile.presets[0];
    _url = null;
    _urlInput = '';
    _isEditingUrl = false;
    _htmlContent = '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Welcome to KPreviewer</title>
</head>
<body>
    <h1>Welcome to KPreviewer</h1>
    <p>Your Universal HTML Previewer</p>
    <p>Select a device profile and start previewing your HTML content or URLs.</p>
</body>
</html>
''';
    notifyListeners();
  }

  // Utility methods
  String get currentContentType => hasUrl ? 'URL' : 'HTML';
  
  String get displayTitle {
    if (hasUrl) {
      return _url!;
    } else {
      // Extract title from HTML if possible
      final titleMatch = RegExp(r'<title[^>]*>([^<]+)</title>', caseSensitive: false).firstMatch(_htmlContent);
      return titleMatch?.group(1) ?? 'HTML Preview';
    }
  }

  // Performance optimization for 4K rendering
  bool get shouldOptimizeForPerformance => _currentDevice.id == 'monitor';
  
  // Get appropriate quality settings based on device
  Map<String, dynamic> getPerformanceSettings() {
    if (shouldOptimizeForPerformance) {
      return {
        'hardwareAcceleration': true,
        'cacheEnabled': true,
        'clearCache': false,
        'enableJavaScript': true,
        'optimalQuality': 'medium',
      };
    } else {
      return {
        'hardwareAcceleration': true,
        'cacheEnabled': true,
        'clearCache': false,
        'enableJavaScript': true,
        'optimalQuality': 'high',
      };
    }
  }
}
