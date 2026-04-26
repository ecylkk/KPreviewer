import 'package:flutter/material.dart';
import '../models/device_profile.dart';

class DeviceSelector extends StatelessWidget {
  final List<DeviceProfile> devices;
  final DeviceProfile selectedDevice;
  final Function(DeviceProfile) onDeviceSelected;

  const DeviceSelector({
    super.key,
    required this.devices,
    required this.selectedDevice,
    required this.onDeviceSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.9),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Device list
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: devices.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final device = devices[index];
                final isSelected = device.id == selectedDevice.id;
                
                return GestureDetector(
                  onTap: () => onDeviceSelected(device),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected 
                        ? Colors.blue.withOpacity(0.2)
                        : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected 
                          ? Colors.blue.withOpacity(0.5)
                          : Colors.white.withOpacity(0.1),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getDeviceIcon(device.id),
                          size: 20,
                          color: isSelected ? Colors.blue : Colors.white70,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          device.name,
                          style: TextStyle(
                            color: isSelected ? Colors.blue : Colors.white70,
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        Text(
                          '${device.width}×${device.height}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Device info button
          Container(
            margin: const EdgeInsets.only(left: 8),
            child: IconButton(
              onPressed: () => _showDeviceInfo(context),
              icon: const Icon(
                Icons.info_outline,
                color: Colors.white70,
                size: 20,
              ),
              tooltip: 'Device Information',
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDeviceIcon(String deviceId) {
    switch (deviceId) {
      case 'mobile':
        return Icons.smartphone;
      case 'tablet':
        return Icons.tablet;
      case 'laptop':
        return Icons.laptop;
      case 'monitor':
        return Icons.desktop_windows;
      default:
        return Icons.devices;
    }
  }

  void _showDeviceInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1a1a1a),
        title: Text(
          'Device Profile: ${selectedDevice.name}',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Resolution', '${selectedDevice.width} × ${selectedDevice.height}'),
            _buildInfoRow('Aspect Ratio', selectedDevice.aspectRatio.toStringAsFixed(2)),
            _buildInfoRow('Pixel Ratio', '${selectedDevice.pixelRatio}x'),
            _buildInfoRow('User Agent', selectedDevice.isDesktop ? 'Desktop' : 'Mobile'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                selectedDevice.userAgent,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 10,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
