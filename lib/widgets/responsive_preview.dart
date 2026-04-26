import 'package:flutter/material.dart';
import '../models/device_profile.dart';

class ResponsivePreview extends StatefulWidget {
  final DeviceProfile deviceProfile;
  final Widget child;
  final double availableWidth;
  final double availableHeight;

  const ResponsivePreview({
    super.key,
    required this.deviceProfile,
    required this.child,
    required this.availableWidth,
    required this.availableHeight,
  });

  @override
  State<ResponsivePreview> createState() => _ResponsivePreviewState();
}

class _ResponsivePreviewState extends State<ResponsivePreview> {
  final TransformationController _transformationController = TransformationController();
  double _currentScale = 1.0;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  double _calculateOptimalScale() {
    final deviceWidth = widget.deviceProfile.width.toDouble();
    final deviceHeight = widget.deviceProfile.height.toDouble();
    
    // Calculate scale to fit device within available space
    final widthScale = widget.availableWidth / deviceWidth;
    final heightScale = widget.availableHeight / deviceHeight;
    
    // Use the smaller scale to ensure the entire device fits
    double optimalScale = widthScale < heightScale ? widthScale : heightScale;
    
    // For very large screens (like 4K), ensure minimum scale for usability
    if (widget.deviceProfile.id == 'monitor' && optimalScale < 0.1) {
      optimalScale = 0.1;
    }
    
    return optimalScale.clamp(0.05, 1.0);
  }

  void _onInteractionEnd(ScaleEndDetails details) {
    final matrix = _transformationController.value;
    _currentScale = matrix.getMaxScaleOnAxis();
    setState(() {});
  }

  void _resetZoom() {
    setState(() {
      _currentScale = _calculateOptimalScale();
      _transformationController.value = Matrix4.identity()..scale(_currentScale);
    });
  }

  @override
  Widget build(BuildContext context) {
    final optimalScale = _calculateOptimalScale();
    final deviceWidth = widget.deviceProfile.width.toDouble();
    final deviceHeight = widget.deviceProfile.height.toDouble();
    final scalePercentage = (_currentScale * 100).toStringAsFixed(1);

    // Initialize scale if not set
    if (_currentScale == 1.0 && _transformationController.value.getMaxScaleOnAxis() == 1.0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _resetZoom();
      });
    }

    return Stack(
      children: [
        // InteractiveViewer for zoom and pan
        InteractiveViewer(
          transformationController: _transformationController,
          onInteractionEnd: _onInteractionEnd,
          boundaryMargin: const EdgeInsets.all(100),
          minScale: 0.05,
          maxScale: 5.0,
          child: Center(
            child: Transform.scale(
              scale: optimalScale,
              child: Container(
                width: deviceWidth,
                height: deviceHeight,
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
        
        // Scale indicator and controls
        Positioned(
          top: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$scalePercentage% Scale',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.deviceProfile.name}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Reset zoom button
        Positioned(
          bottom: 16,
          right: 16,
          child: FloatingActionButton.small(
            onPressed: _resetZoom,
            backgroundColor: Colors.black.withOpacity(0.8),
            child: const Icon(Icons.center_focus_strong, color: Colors.white, size: 16),
          ),
        ),
      ],
    );
  }
}
