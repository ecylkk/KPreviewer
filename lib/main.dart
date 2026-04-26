import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

enum AppTheme { classic, oneDarkPro }

// --- Syntax Highlighting Controller ---
class SyntaxHighlightingController extends TextEditingController {
  AppTheme currentTheme;

  SyntaxHighlightingController({required String text, required this.currentTheme}) : super(text: text);

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    List<TextSpan> children = [];
    final String text = this.text;

    // Define Colors based on Theme
    final bool isOneDark = currentTheme == AppTheme.oneDarkPro;
    
    final Color tagCol = isOneDark ? const Color(0xFFE06C75) : const Color(0xFF569CD6);
    final Color attrCol = isOneDark ? const Color(0xFFD19A66) : const Color(0xFF9CDCFE);
    final Color strCol = isOneDark ? const Color(0xFF98C379) : const Color(0xFFCE9178);
    final Color commentCol = isOneDark ? const Color(0xFF5C6370) : const Color(0xFF6A9955);
    final Color bracketCol = isOneDark ? const Color(0xFFABB2BF) : const Color(0xFF808080);
    final Color defaultCol = isOneDark ? const Color(0xFFABB2BF) : const Color(0xFFD4D4D4);

    // Regex Rules
    final RegExp combinedRE = RegExp(
      r'(<!--[\s\S]*?-->)|' // 1: Comment
      r'(<[\/]?[a-zA-Z0-9]+)|' // 2: Tag Name
      r'([\s][a-zA-Z0-9-]+(?==))|' // 3: Attribute Name
      r'("[^"]*"|' r"'[^']*')|" // 4: String
      r'([<>])', // 5: Brackets
      multiLine: true,
    );

    int lastMatchEnd = 0;

    text.splitMapJoin(
      combinedRE,
      onMatch: (Match match) {
        // Text before match
        if (match.start > lastMatchEnd) {
          children.add(TextSpan(text: text.substring(lastMatchEnd, match.start), style: style?.copyWith(color: defaultCol)));
        }

        if (match.group(1) != null) {
          children.add(TextSpan(text: match.group(1), style: style?.copyWith(color: commentCol, fontStyle: FontStyle.italic)));
        } else if (match.group(2) != null) {
          children.add(TextSpan(text: match.group(2), style: style?.copyWith(color: tagCol, fontWeight: FontWeight.bold)));
        } else if (match.group(3) != null) {
          children.add(TextSpan(text: match.group(3), style: style?.copyWith(color: attrCol)));
        } else if (match.group(4) != null) {
          children.add(TextSpan(text: match.group(4), style: style?.copyWith(color: strCol)));
        } else if (match.group(5) != null) {
          children.add(TextSpan(text: match.group(5), style: style?.copyWith(color: bracketCol)));
        }

        lastMatchEnd = match.end;
        return "";
      },
      onNonMatch: (String nonMatch) {
        if (lastMatchEnd < text.length) {
          // Handled by splitMapJoin structure mostly, but we catch trailing
        }
        return "";
      },
    );

    if (lastMatchEnd < text.length) {
      children.add(TextSpan(text: text.substring(lastMatchEnd), style: style?.copyWith(color: defaultCol)));
    }

    return TextSpan(style: style, children: children);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KPreviewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        colorScheme: ColorScheme.dark(
          primary: Colors.blueAccent,
          secondary: Colors.blueAccent.shade100,
        ),
      ),
      home: const SplitScreenPreviewer(),
    );
  }
}

class SplitScreenPreviewer extends StatefulWidget {
  const SplitScreenPreviewer({super.key});

  @override
  State<SplitScreenPreviewer> createState() => _SplitScreenPreviewerState();
}

class _SplitScreenPreviewerState extends State<SplitScreenPreviewer> {
  late SyntaxHighlightingController _htmlController;
  InAppWebViewController? _webViewController;
  double _simulatedWidth = 360.0;
  bool _isFullScreen = false;
  double _topFraction = 0.5;
  AppTheme _currentTheme = AppTheme.classic;
  bool _isOneDarkProUnlocked = false; 
  bool _hasVisitedGithub = false; // Must visit flag
  Timer? _debounce;

  final String _githubUrl = "https://github.com/ecylkk"; 

  @override
  void initState() {
    super.initState();
    _htmlController = SyntaxHighlightingController(
      text: '''<div style="text-align: center; padding: 20px; font-family: sans-serif;">
  <h1 style="color: #4CAF50;">Hello, ecylkk!</h1>
  <p>One Dark Pro syntax highlighting is now active.</p>
  <button style="padding: 10px 20px; font-size: 16px; background-color: #C678DD; color: white; border: none; border-radius: 5px;">Unlock Skin</button>
</div>''',
      currentTheme: _currentTheme,
    );
    _htmlController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _htmlController.removeListener(_onTextChanged);
    _htmlController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // --- Theme Helpers ---
  Color get _bgMain => _currentTheme == AppTheme.oneDarkPro ? const Color(0xFF282C34) : const Color(0xFF1E1E1E);
  Color get _bgEditor => _currentTheme == AppTheme.oneDarkPro ? const Color(0xFF282C34) : const Color(0xFF1E1E1E);
  Color get _bgToolbar => _currentTheme == AppTheme.oneDarkPro ? const Color(0xFF21252B) : const Color(0xFF252526);
  Color get _accentColor => _currentTheme == AppTheme.oneDarkPro ? const Color(0xFFC678DD) : Colors.blueAccent;
  Color get _dividerColor => _currentTheme == AppTheme.oneDarkPro ? const Color(0xFF181A1F) : const Color(0xFF2D2D2D);

  void _onTextChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _updateWebViewContent();
    });
  }

  String _getWrappedHtml(String body, double width) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=$width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    body { margin: 0; padding: 0; width: 100%; height: 100vh; box-sizing: border-box; overflow-x: hidden; background-color: #ffffff; color: #000000; font-family: sans-serif; }
  </style>
</head>
<body> $body </body>
</html>
''';
  }

  void _updateWebViewContent() {
    if (_webViewController != null) {
      final html = _getWrappedHtml(_htmlController.text, _simulatedWidth);
      _webViewController!.loadData(data: html);
    }
  }

  void _setDeviceWidth(double width) {
    setState(() => _simulatedWidth = width);
    _updateWebViewContent();
  }

  void _showUnlockDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Force mandatory interaction
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('解锁 One Dark Pro 皮肤'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('你需要前往作者 ecylkk 的 GitHub 主页点个 Star/Fork 才能永久解锁！'),
              const SizedBox(height: 15),
              if (!_hasVisitedGithub) 
                const Text('⚠️ 请先点击下方按钮访问主页', style: TextStyle(color: Colors.amber, fontSize: 12)),
            ],
          ),
          actions: [
            ElevatedButton.icon(
              onPressed: () async {
                if (await canLaunchUrl(Uri.parse(_githubUrl))) {
                  await launchUrl(Uri.parse(_githubUrl));
                  setState(() => _hasVisitedGithub = true);
                  setDialogState(() {}); // Refresh dialog button state
                }
              },
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('访问 ecylkk 主页'),
            ),
            TextButton(
              onPressed: _hasVisitedGithub ? () {
                setState(() {
                  _isOneDarkProUnlocked = true;
                  _currentTheme = AppTheme.oneDarkPro;
                  _htmlController.currentTheme = AppTheme.oneDarkPro;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('🎉 One Dark Pro 全套皮肤（含代码高亮）已开启！')),
                );
              } : null, // Disabled until visited
              child: Text('我已点星', style: TextStyle(color: _hasVisitedGithub ? Colors.green : Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomWidthDialog() {
    final TextEditingController widthController = TextEditingController(text: _simulatedWidth.toInt().toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('自定义宽度 (px)'),
        content: TextField(
          controller: widthController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: "例如：1080"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              final double? newWidth = double.tryParse(widthController.text);
              if (newWidth != null && newWidth > 0) _setDeviceWidth(newWidth);
              Navigator.pop(context);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isFullScreen) {
      return Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              _buildPreviewArea(),
              Positioned(
                top: 10, right: 10,
                child: FloatingActionButton.small(
                  backgroundColor: Colors.black87,
                  onPressed: () => setState(() => _isFullScreen = false),
                  child: const Icon(Icons.close_fullscreen, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _bgMain,
      appBar: AppBar(
        title: const Text('KPreviewer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: _bgToolbar,
        toolbarHeight: 45,
        actions: [
          PopupMenuButton<AppTheme>(
            icon: const Icon(Icons.palette_outlined),
            onSelected: (theme) {
              if (theme == AppTheme.oneDarkPro && !_isOneDarkProUnlocked) {
                _showUnlockDialog();
              } else {
                setState(() {
                  _currentTheme = theme;
                  _htmlController.currentTheme = theme;
                });
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: AppTheme.classic, child: Text('经典深色')),
              PopupMenuItem(
                value: AppTheme.oneDarkPro,
                child: Row(
                  children: [
                    const Text('One Dark Pro'),
                    const SizedBox(width: 8),
                    if (!_isOneDarkProUnlocked) const Icon(Icons.lock, size: 14, color: Colors.amber),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final totalHeight = constraints.maxHeight;
          const dividerHeight = 24.0; 
          final availableHeight = totalHeight - dividerHeight;
          double topHeight = availableHeight * _topFraction;
          if (topHeight < 50) topHeight = 50;
          if (availableHeight - topHeight < 50) topHeight = availableHeight - 50;
          final bottomHeight = availableHeight - topHeight;

          return Column(
            children: [
              SizedBox(
                height: topHeight,
                child: Container(
                  color: _bgEditor,
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _htmlController,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    decoration: const InputDecoration(border: InputBorder.none, hintText: 'Enter HTML here...', hintStyle: TextStyle(color: Colors.grey)),
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: (details) => setState(() {
                  _topFraction += details.delta.dy / availableHeight;
                  if (_topFraction < 0.1) _topFraction = 0.1;
                  if (_topFraction > 0.9) _topFraction = 0.9;
                }),
                child: Container(
                  height: dividerHeight, width: double.infinity, color: _dividerColor,
                  child: Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: _accentColor.withOpacity(0.5), borderRadius: BorderRadius.circular(2)))),
                ),
              ),
              SizedBox(
                height: bottomHeight,
                child: Container(
                  color: const Color(0xFF333333),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
                        color: _bgToolbar,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildDeviceButton('手机', 360.0, Icons.phone_android),
                              const SizedBox(width: 4),
                              _buildDeviceButton('平板', 768.0, Icons.tablet_mac),
                              const SizedBox(width: 4),
                              _buildDeviceButton('电脑', 1920.0, Icons.desktop_windows),
                              const SizedBox(width: 4),
                              OutlinedButton.icon(
                                onPressed: _showCustomWidthDialog,
                                icon: const Icon(Icons.edit, size: 14),
                                label: const Text('自定义', style: TextStyle(fontSize: 12)),
                                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0), side: BorderSide(color: _accentColor.withOpacity(0.5)), minimumSize: const Size(0, 28)),
                              ),
                              const SizedBox(width: 4),
                              ElevatedButton.icon(
                                onPressed: () => setState(() => _isFullScreen = true),
                                icon: const Icon(Icons.fullscreen, size: 14),
                                label: const Text('全屏预览', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade600, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0), minimumSize: const Size(0, 28)),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(child: Padding(padding: const EdgeInsets.all(12.0), child: _buildPreviewArea())),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPreviewArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double scale = constraints.maxWidth / _simulatedWidth;
        if (scale > 1.0) scale = 1.0; 
        double simulatedHeight = constraints.maxHeight / scale;
        return Center(
          child: FittedBox(
            fit: BoxFit.contain, alignment: Alignment.topCenter,
            child: Container(
              width: _simulatedWidth, height: simulatedHeight,
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Colors.grey.shade700, width: 2.0 / scale), boxShadow: [if (!_isFullScreen) BoxShadow(color: Colors.black54, blurRadius: 10.0 / scale, offset: Offset(0, 5 / scale))]),
              child: InAppWebView(
                initialData: InAppWebViewInitialData(data: _getWrappedHtml(_htmlController.text, _simulatedWidth)),
                initialSettings: InAppWebViewSettings(useShouldOverrideUrlLoading: false, mediaPlaybackRequiresUserGesture: false, transparentBackground: true, supportZoom: false),
                onWebViewCreated: (controller) => _webViewController = controller,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeviceButton(String label, double width, IconData icon) {
    final isSelected = _simulatedWidth == width;
    return ElevatedButton.icon(
      onPressed: () => _setDeviceWidth(width),
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      style: ElevatedButton.styleFrom(backgroundColor: isSelected ? _accentColor : Colors.grey.shade800, foregroundColor: isSelected ? Colors.white : Colors.grey.shade300, elevation: isSelected ? 2 : 0, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0), minimumSize: const Size(0, 28), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.0))),
    );
  }
}
