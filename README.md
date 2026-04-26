# KPreviewer - Universal HTML Previewer

A high-performance Flutter application for previewing HTML content and URLs across multiple device profiles while maintaining portrait orientation on mobile devices.

## 🚀 Features

### Core Functionality
- **Multi-Device Preview**: Simulate 4 device profiles (Mobile, Tablet, Laptop, 32" 4K Monitor)
- **Responsive Scaling Engine**: Intelligent scaling with Transform.scale and InteractiveViewer
- **Pinch-to-Zoom**: Pan and zoom across large canvases (especially 4K content)
- **Real-time HTML Editing**: Live preview with expandable editor sheet
- **URL Loading**: Preview live websites with automatic User-Agent switching

### Device Profiles
- **Mobile**: 390×844 (iPhone 15) - iOS Safari User-Agent
- **Tablet**: 820×1180 (iPad Air) - iPad Safari User-Agent  
- **Laptop**: 1440×900 (MacBook Pro 14) - Chrome Desktop User-Agent
- **32" Monitor**: 3840×2160 (4K Desktop) - Chrome Desktop User-Agent

### Advanced Features
- **Smart User-Agent Switching**: Automatically switches to desktop mode for laptop/monitor profiles
- **Viewport Meta Injection**: Proper viewport tags prevent layout collapse
- **Performance Optimization**: Special handling for 4K rendering to prevent memory lag
- **Minimalist Pro Dark Theme**: High-contrast interface optimized for long editing sessions

## 🏗️ Architecture

### Modular Structure
```
lib/
├── models/
│   └── device_profile.dart          # Device profile definitions
├── providers/
│   └── preview_provider.dart        # State management with Provider
├── widgets/
│   ├── device_selector.dart         # Device selection UI
│   ├── responsive_preview.dart      # Scaling engine & InteractiveViewer
│   ├── webview_wrapper.dart         # WebView with UA switching
│   └── html_editor_sheet.dart       # Expandable HTML editor
└── main.dart                      # App entry point & theming
```

### Key Components

#### DeviceProfile Model
- Resolution and aspect ratio calculations
- User-Agent strings for mobile/desktop detection
- Viewport meta tag generation
- Performance optimization flags

#### ResponsivePreview Widget
- Transform.scale for device fitting
- InteractiveViewer for pinch-to-zoom
- Automatic scale calculation based on available space
- Reset zoom functionality

#### WebViewWrapper
- flutter_inappwebview integration
- Dynamic User-Agent switching
- HTML processing with viewport injection
- Error handling and loading states

#### PreviewProvider (State Management)
- Current device tracking
- URL/HTML content management
- Performance settings per device
- Real-time content synchronization

## 🛠️ Technical Stack

- **Flutter 3.x** - Modern UI framework
- **Provider 6.1.1** - Lightweight state management
- **flutter_inappwebview 6.0.0** - Advanced WebView with desktop support
- **Material Design 3** - Dark theme with high contrast

## 📱 Usage

### Basic Workflow
1. **Select Device**: Choose from horizontal scrollable device presets
2. **Input Content**: 
   - HTML mode: Edit in expandable bottom sheet
   - URL mode: Enter website address in top bar
3. **Preview**: View scaled content with pinch-to-zoom
4. **Inspect**: Use zoom controls to examine details on large screens

### Advanced Features
- **Device Info**: Tap info icon to see detailed specifications
- **Fullscreen Editor**: Expand HTML editor for larger workspace
- **Quick Actions**: Floating buttons for mode switching and editing
- **Auto-scaling**: 4K content automatically scaled to 10% minimum

## 🎯 Performance Optimizations

### 4K Rendering
- Hardware acceleration enabled
- Intelligent quality settings (medium for 4K, high for others)
- Cache management for large content
- Efficient viewport calculations

### Memory Management
- Lazy loading for WebView content
- Optimized transformation matrices
- Minimal widget rebuilds
- Smart garbage collection hints

## 🔧 Development

### Getting Started
```bash
# Clone and install dependencies
flutter pub get

# Run the application
flutter run
```

### Project Structure
- **Modular Architecture**: Separate concerns for scaling, devices, and UI
- **Provider Pattern**: Reactive state management with minimal boilerplate
- **Component Reusability**: Widgets designed for extensibility
- **Performance First**: Optimized for 4K rendering from day one

### Key Design Decisions
1. **Transform.scale + InteractiveViewer**: Best combination for zoom/pan performance
2. **flutter_inappwebview**: Superior desktop User-Agent control vs webview_flutter
3. **Provider over Riverpod**: Simpler for this scope, better performance
4. **Custom Scaling**: More control than FittedBox for large resolutions

## 📊 Device Specifications

| Device | Resolution | User-Agent | Pixel Ratio | Use Case |
|---------|-------------|--------------|--------------|-----------|
| Mobile | 390×844 | iOS Safari | 3.0x | Mobile-first testing |
| Tablet | 820×1180 | iPad Safari | 2.0x | Tablet layout testing |
| Laptop | 1440×900 | Chrome Desktop | 2.0x | Desktop preview |
| Monitor | 3840×2160 | Chrome Desktop | 1.0x | 4K desktop testing |

## 🎨 UI/UX Design

### Theme
- **Pro Dark Mode**: Deep grays (#0a0a0a, #1a1a1a) with blue accents
- **High Contrast**: Essential for long editing sessions
- **Minimal Interface**: Focus on content, not chrome
- **Responsive Elements**: Adapts to screen sizes and orientations

### Interactions
- **Gesture-based**: Natural pinch-to-zoom and panning
- **Quick Access**: Floating action buttons for common tasks
- **Visual Feedback**: Clear indication of selected devices and modes
- **Smooth Transitions**: 60fps animations for all interactions

## 🔮 Future Enhancements

### Planned Features
- [ ] Custom device profiles
- [ ] Screenshot capture per device
- [ ] CSS grid overlay for debugging
- [ ] Network throttling simulation
- [ ] Color blindness testing modes
- [ ] Export preview images

### Technical Improvements
- [ ] WebAssembly integration for faster rendering
- [ ] Custom WebView for better control
- [ ] GPU acceleration for transformations
- [ ] Memory pooling for large content

## 📄 License

MIT License - Feel free to use and modify for your projects.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Implement your changes with tests
4. Submit a pull request

---

**KPreviewer** - Built with ❤️ using Flutter for the developer community.
