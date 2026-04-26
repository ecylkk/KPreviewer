#!/bin/bash

echo "🚀 开始构建Android HTML预览器APK..."

# 进入项目目录
cd "$(dirname "$0")"

# 检查Android SDK路径
ANDROID_SDK_ROOT="$ANDROID_HOME"
if [ -z "$ANDROID_SDK_ROOT" ]; then
    # 尝试常见路径
    if [ -d "$HOME/Library/Android/sdk" ]; then
        ANDROID_SDK_ROOT="$HOME/Library/Android/sdk"
    elif [ -d "$HOME/Android/Sdk" ]; then
        ANDROID_SDK_ROOT="$HOME/Android/Sdk"
    else
        echo "❌ 找不到Android SDK，请设置ANDROID_HOME环境变量"
        exit 1
    fi
fi

echo "📱 使用Android SDK: $ANDROID_SDK_ROOT"

# 设置构建工具路径
BUILD_TOOLS="$ANDROID_SDK_ROOT/build-tools/34.0.0"
if [ ! -d "$BUILD_TOOLS" ]; then
    # 查找最新的build-tools
    BUILD_TOOLS=$(find "$ANDROID_SDK_ROOT/build-tools" -name "android-*" -type d | sort -V | tail -1)
fi

echo "🔧 使用构建工具: $BUILD_TOOLS"

# 创建输出目录
mkdir -p app/build/outputs/apk/debug

echo "📦 开始编译..."

# 编译资源
echo "🎨 编译资源..."
aapt package -f -m -J project.properties -M project.properties -S app/src/main/res -I "$ANDROID_SDK_ROOT/platforms/android-34/android.jar" --auto-add-overlay -F app/build/outputs/apk/debug/resources.ap_ --debug-mode --custom-package com.kpreviewer.html

# 生成R.java
echo "☕ 生成R.java..."
aapt package -f -m --auto-add-overlay -I app/src/main/res -S app/src/main/res -M AndroidManifest.xml -J app/src/main/java/com/kpreviewer/html/R.java --custom-package com.kpreviewer.html --output-text-symbols app/build/symbols.txt

# 编译Java代码（如果存在）
if [ -f "app/src/main/java/com/kpreviewer/html/MainActivity.kt" ]; then
    echo "☕ 编译Kotlin代码..."
    
    # 创建临时目录结构
    mkdir -p temp_classes/com/kpreviewer/html
    
    # 编译Kotlin文件
    kotlinc -cp "$ANDROID_SDK_ROOT/platforms/android-34/android.jar" -d temp_classes app/src/main/java/com/kpreviewer/html/*.kt
    
    # 转换为DEX格式
    d8 --output app/build/intermediates/dex/debug/mergeDexDebug/classes.dex --min-api 21 temp_classes
    
    echo "✅ Kotlin代码编译完成"
else
    echo "⚠️  未找到Kotlin源文件，跳过编译"
fi

# 创建APK
echo "📦 创建APK..."
cd app/build/outputs/apk/debug

# 创建APK结构
mkdir -p lib
cp "$ANDROID_SDK_ROOT/platforms/android-34/android.jar" lib/

# 复制编译的classes（如果存在）
if [ -f "../../intermediates/dex/debug/mergeDexDebug/classes.dex" ]; then
    cp ../../intermediates/dex/debug/mergeDexDebug/classes.dex classes.dex
fi

# 复制资源
cp resources.ap_ .

# 创建MANIFEST.MF
echo "Manifest-Version: 1.0" > MANIFEST.MF
echo "Created-By: HTML预览器构建脚本" >> MANIFEST.MF

# 打包APK
echo "📦 打包APK..."
jar cvfm HTML预览器-debug.apk MANIFEST.MF -C . .

echo "✅ APK构建完成！"
echo "📍 APK位置: app/build/outputs/apk/debug/HTML预览器-debug.apk"

# 签名APK（如果有debug keystore）
if [ -f "$HOME/.android/debug.keystore" ]; then
    echo "🔐 签名APK..."
    jarsigner -verbose -sigalg SHA1 -digestalg SHA1 -keystore "$HOME/.android/debug.keystore" -storepass android -keypass android HTML预览器-debug.apk androiddebugkey
    echo "✅ APK签名完成！"
else
    echo "⚠️  未找到debug keystore，APK未签名"
    echo "💡 如需签名，请创建debug keystore或使用Android Studio签名"
fi

echo ""
echo "🎉 HTML预览器APK构建完成！"
echo "📱 安装方法："
echo "   adb install app/build/outputs/apk/debug/HTML预览器-debug.apk"
echo ""
echo "🔍 如果遇到问题："
echo "   1. 确保Android SDK已正确安装"
echo "   2. 检查build-tools版本"
echo "   3. 使用Android Studio构建更可靠"
