import 'package:flutter/material.dart';

class HtmlEditorSheet extends StatefulWidget {
  final String initialContent;
  final Function(String) onContentChanged;
  final VoidCallback? onClose;

  const HtmlEditorSheet({
    super.key,
    required this.initialContent,
    required this.onContentChanged,
    this.onClose,
  });

  @override
  State<HtmlEditorSheet> createState() => _HtmlEditorSheetState();
}

class _HtmlEditorSheetState extends State<HtmlEditorSheet> {
  late TextEditingController _controller;
  bool _isFullscreen = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final sheetHeight = _isFullscreen ? screenHeight * 0.95 : screenHeight * 0.4;

    return Container(
      height: sheetHeight,
      decoration: BoxDecoration(
        color: const Color(0xFF1a1a1a),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Icon(
                  Icons.code,
                  color: Colors.blue,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'HTML Editor',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                
                // Line count
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_controller.text.split('\n').length} lines',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Fullscreen toggle
                IconButton(
                  onPressed: () => setState(() => _isFullscreen = !_isFullscreen),
                  icon: Icon(
                    _isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                    color: Colors.white70,
                    size: 20,
                  ),
                  tooltip: _isFullscreen ? 'Exit Fullscreen' : 'Enter Fullscreen',
                ),
                
                // Close button
                IconButton(
                  onPressed: widget.onClose ?? () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white70,
                    size: 20,
                  ),
                  tooltip: 'Close Editor',
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // Toolbar
          _buildToolbar(),
          
          const SizedBox(height: 8),
          
          // Editor
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF0a0a0a),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                maxLines: null,
                expands: true,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 14,
                  height: 1.5,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                  hintText: 'Enter your HTML code here...',
                  hintStyle: TextStyle(
                    color: Colors.white30,
                    fontFamily: 'monospace',
                  ),
                ),
                onChanged: widget.onContentChanged,
              ),
            ),
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildToolbarButton(
            icon: Icons.format_bold,
            tooltip: 'Bold',
            onPressed: () => _insertText('<strong>', '</strong>'),
          ),
          _buildToolbarButton(
            icon: Icons.format_italic,
            tooltip: 'Italic',
            onPressed: () => _insertText('<em>', '</em>'),
          ),
          _buildToolbarButton(
            icon: Icons.title,
            tooltip: 'Heading',
            onPressed: () => _insertText('<h1>', '</h1>'),
          ),
          _buildToolbarButton(
            icon: Icons.format_list_bulleted,
            tooltip: 'List',
            onPressed: () => _insertText('<ul>\n  <li>', '</li>\n</ul>'),
          ),
          _buildToolbarButton(
            icon: Icons.link,
            tooltip: 'Link',
            onPressed: () => _insertText('<a href="">', '</a>'),
          ),
          _buildToolbarButton(
            icon: Icons.image,
            tooltip: 'Image',
            onPressed: () => _insertText('<img src="" alt="">', ''),
          ),
          const SizedBox(width: 8),
          const VerticalDivider(
            color: Colors.white24,
            width: 1,
          ),
          const SizedBox(width: 8),
          _buildToolbarButton(
            icon: Icons.content_copy,
            tooltip: 'Copy All',
            onPressed: () => _copyAll(),
          ),
          _buildToolbarButton(
            icon: Icons.clear_all,
            tooltip: 'Clear All',
            onPressed: () => _clearAll(),
          ),
          _buildToolbarButton(
            icon: Icons.refresh,
            tooltip: 'Reset to Default',
            onPressed: () => _resetToDefault(),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbarButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: Colors.white70,
          size: 18,
        ),
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(
          minWidth: 36,
          minHeight: 36,
        ),
      ),
    );
  }

  void _insertText(String before, String after) {
    final text = _controller.text;
    final selection = _controller.selection;
    
    if (selection.isValid) {
      final selectedText = text.substring(selection.start, selection.end);
      final newText = text.replaceRange(
        selection.start,
        selection.end,
        '$before$selectedText$after',
      );
      
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: selection.start + before.length + selectedText.length + after.length,
        ),
      );
    } else {
      final cursorPos = selection.baseOffset;
      final newText = text.replaceRange(
        cursorPos,
        cursorPos,
        '$before$after',
      );
      
      _controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(
          offset: cursorPos + before.length,
        ),
      );
    }
    
    _focusNode.requestFocus();
  }

  void _copyAll() {
    // In a real app, you'd use flutter/services to copy to clipboard
    // For now, just select all text
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
    _focusNode.requestFocus();
  }

  void _clearAll() {
    _controller.clear();
    _focusNode.requestFocus();
  }

  void _resetToDefault() {
    const defaultHtml = '''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Page</title>
</head>
<body>
    <h1>Hello World</h1>
    <p>Welcome to your HTML preview!</p>
</body>
</html>''';
    
    _controller.text = defaultHtml;
    _focusNode.requestFocus();
  }
}
