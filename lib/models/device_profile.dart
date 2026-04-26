class DeviceProfile {
  final String name;
  final String id;
  final int width;
  final int height;
  final String userAgent;
  final double pixelRatio;

  const DeviceProfile({
    required this.name,
    required this.id,
    required this.width,
    required this.height,
    required this.userAgent,
    this.pixelRatio = 2.0,
  });

  static const List<DeviceProfile> presets = [
    DeviceProfile(
      name: 'Mobile',
      id: 'mobile',
      width: 390,
      height: 844,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
      pixelRatio: 3.0,
    ),
    DeviceProfile(
      name: 'Tablet',
      id: 'tablet',
      width: 820,
      height: 1180,
      userAgent: 'Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
      pixelRatio: 2.0,
    ),
    DeviceProfile(
      name: 'Laptop',
      id: 'laptop',
      width: 1440,
      height: 900,
      userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      pixelRatio: 2.0,
    ),
    DeviceProfile(
      name: '32" Monitor',
      id: 'monitor',
      width: 3840,
      height: 2160,
      userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      pixelRatio: 1.0,
    ),
  ];

  double get aspectRatio => width / height;
  
  bool get isDesktop => id == 'laptop' || id == 'monitor';
  
  String get viewportMeta => '<meta name="viewport" content="width=$width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceProfile &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'DeviceProfile(name: $name, width: $width, height: $height)';
}
