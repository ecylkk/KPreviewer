# HTML预览器 - Android应用

一个简单易用的Android应用，支持HTML代码输入和多设备预览功能。

## 🚀 主要功能

### 核心功能
- **多设备预览**: 支持手机、平板、电脑三种设备模式
- **实时编辑**: HTML代码实时预览，带防抖优化
- **智能缩放**: 根据屏幕尺寸自动计算缩放比例
- **用户代理切换**: 不同设备使用对应的User-Agent

### 设备配置
- **手机模式**: 390×844 - iOS Safari User-Agent
- **平板模式**: 820×1180 - iPad Safari User-Agent  
- **电脑模式**: 1440×900 - Chrome Desktop User-Agent

### 界面特性
- **深色主题**: 专业的深色界面设计
- **响应式布局**: 适配不同屏幕尺寸
- **实时缩放显示**: 显示当前缩放百分比
- **水平滚动**: 设备选择器支持水平滚动

## 🏗️ 项目结构

```
android_app/
├── app/
│   ├── build.gradle                 # 应用构建配置
│   └── src/main/
│       ├── AndroidManifest.xml      # 应用权限和配置
│       ├── java/com/kpreviewer/html/
│       │   ├── MainActivity.kt        # 主Activity代码
│       │   └── data/
│       │       └── DeviceProfile.kt    # 设备配置数据类
│       └── res/
│           ├── layout/
│           │   └── activity_main.xml # 主界面布局
│           ├── values/
│           │   ├── strings.xml     # 字符串资源
│           │   ├── colors.xml      # 颜色资源
│           │   └── styles.xml      # 样式主题
│           └── drawable/
│               ├── ic_device_background.xml        # 设备按钮背景
│               └── ic_device_selected_background.xml # 选中状态背景
└── README.md                    # 项目说明文档
```

## 📱 使用方法

### 基本操作
1. **选择设备**: 点击顶部的设备按钮（手机/平板/电脑）
2. **输入HTML**: 在底部编辑器中输入HTML代码
3. **实时预览**: 上方WebView会实时显示预览效果
4. **查看缩放**: 右上角显示当前缩放比例

### 高级功能
- **自动User-Agent**: 切换设备时自动更新WebView的User-Agent
- **Viewport注入**: 自动注入正确的viewport meta标签
- **防抖编辑**: HTML输入带500ms防抖，避免频繁刷新
- **智能缩放**: 根据容器宽度自动计算最适合的缩放比例

## 🎨 界面设计

### 布局结构
```
┌─────────────────────────────────────┐
│        设备选择器 (水平滚动)        │
├─────────────────────────────────────┤
│                                 │
│         WebView预览区域          │
│    [缩放信息]                  │
│                                 │
├─────────────────────────────────────┤
│        HTML编辑器                │
│  ┌─────────────────────────────┐ │
│  │     实时预览              │ │
│  │     HTML代码输入            │ │
│  └─────────────────────────────┘ │
└─────────────────────────────────────┘
```

### 主题特色
- **Material Design 3**: 使用最新的Material Design设计语言
- **深色模式**: 专业的深色主题，适合长时间使用
- **高对比度**: 确保文字和背景有足够对比度
- **圆角设计**: 现代化的圆角卡片设计

## 🔧 技术实现

### 核心技术栈
- **Kotlin**: 现代化的Android开发语言
- **WebView**: 原生WebView组件，支持JavaScript
- **ConstraintLayout**: 灵活的约束布局
- **Material Design 3**: Google最新设计系统

### 关键实现

#### 设备配置管理
```kotlin
data class DeviceProfile(
    val id: String,
    val name: String,
    val width: Int,
    val height: Int,
    val userAgent: String,
    val isDesktop: Boolean = false
)
```

#### 实时预览机制
```kotlin
htmlEditor.addTextChangedListener { text ->
    // 防抖处理
    htmlEditor.postDelayed({
        refreshPreview()
    }, 500)
}
```

#### 智能缩放算法
```kotlin
private fun calculateScale() {
    val containerWidth = webView.width.toFloat()
    val deviceWidth = currentDevice.width.toFloat()
    currentScale = (containerWidth / deviceWidth).coerceAtMost(1.0f)
}
```

## 📊 设备规格

| 设备 | 分辨率 | User-Agent类型 | 用途 |
|------|--------|---------------|------|
| 手机 | 390×844 | iOS Safari | 移动端测试 |
| 平板 | 820×1180 | iPad Safari | 平板布局测试 |
| 电脑 | 1440×900 | Chrome Desktop | 桌面预览 |

## 🚀 编译和运行

### 环境要求
- Android Studio Arctic Fox | 2020.3.1 或更高版本
- Android SDK API 21+ (Android 5.0+)
- Kotlin 1.8+

### 编译步骤
```bash
# 进入项目目录
cd android_app

# 编译APK
./gradlew assembleDebug

# 安装到设备
./gradlew installDebug
```

### 运行应用
1. 在Android Studio中打开项目
2. 连接Android设备或启动模拟器
3. 点击运行按钮
4. 或使用命令行：`./gradlew installDebug`

## 🔮 功能特点

### 已实现功能
- ✅ 多设备切换（手机/平板/电脑）
- ✅ HTML实时编辑和预览
- ✅ 智能缩放和响应式布局
- ✅ User-Agent自动切换
- ✅ Viewport meta标签注入
- ✅ 防抖编辑优化
- ✅ 深色主题界面
- ✅ Material Design 3设计

### 性能优化
- **防抖机制**: HTML输入500ms防抖，避免频繁刷新
- **智能渲染**: 只在内容变化时更新WebView
- **内存管理**: 合理的WebView配置，避免内存泄漏
- **布局优化**: 使用ConstraintLayout减少布局层级

## 📄 许可证

MIT License - 可自由使用和修改。

## 🤝 贡献

欢迎提交Issue和Pull Request来改进这个项目。

---

**HTML预览器** - 用❤️为开发者社区构建的Android应用。
