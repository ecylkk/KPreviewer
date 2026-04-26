package com.kpreviewer.html

import android.annotation.SuppressLint
import android.os.Bundle
import android.view.View
import android.webkit.WebChromeClient
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.*
import androidx.appcompat.app.AppCompatActivity
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import com.kpreviewer.html.data.DeviceProfile

class MainActivity : AppCompatActivity() {
    
    private lateinit var webView: WebView
    private lateinit var htmlEditor: EditText
    private lateinit var deviceContainer: LinearLayout
    private lateinit var scaleInfo: TextView
    private var currentDevice: DeviceProfile = DeviceProfile.getDefault()
    private var currentScale: Float = 1.0f
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
        
        // 设置状态栏
        setupStatusBar()
        
        // 初始化视图
        initViews()
        
        // 设置设备选择器
        setupDeviceSelector()
        
        // 设置WebView
        setupWebView()
        
        // 设置HTML编辑器
        setupHtmlEditor()
        
        // 加载默认HTML
        loadDefaultHtml()
    }
    
    private fun setupStatusBar() {
        WindowCompat.setDecorFitsSystemWindows(window, false)
        WindowInsetsControllerCompat.getWindowInsetsController(window)?.hide(
            WindowInsetsCompat.Type.statusBars()
        )
    }
    
    private fun initViews() {
        webView = findViewById(R.id.webView)
        htmlEditor = findViewById(R.id.htmlEditor)
        deviceContainer = findViewById(R.id.deviceContainer)
        scaleInfo = findViewById(R.id.scaleInfo)
        
        // 设置刷新按钮
        findViewById<FloatingActionButton>(R.id.refreshButton).setOnClickListener {
            refreshPreview()
        }
    }
    
    private fun setupDeviceSelector() {
        DeviceProfile.devices.forEach { device ->
            val button = createDeviceButton(device)
            deviceContainer.addView(button)
        }
        
        // 默认选中第一个设备
        selectDevice(DeviceProfile.devices.first())
    }
    
    private fun createDeviceButton(device: DeviceProfile): TextView {
        val button = TextView(this).apply {
            text = device.name
            setPadding(32, 16, 32, 16)
            setTextColor(0xFFCCCCCC.toInt())
            textSize = 14f
            isClickable = true
            background = getDrawable(R.drawable.ic_device_background)
            
            setOnClickListener {
                selectDevice(device)
            }
        }
        
        // 设置选中状态
        updateButtonState(button, device.id == currentDevice.id)
        
        return button
    }
    
    private fun updateButtonState(button: TextView, isSelected: Boolean) {
        if (isSelected) {
            button.setTextColor(0xFF2196F3.toInt())
            button.background = getDrawable(R.drawable.ic_device_selected_background)
        } else {
            button.setTextColor(0xFFCCCCCC.toInt())
            button.background = getDrawable(R.drawable.ic_device_background)
        }
    }
    
    private fun selectDevice(device: DeviceProfile) {
        currentDevice = device
        
        // 更新按钮状态
        for (i in 0 until deviceContainer.childCount) {
            val button = deviceContainer.getChildAt(i) as TextView
            updateButtonState(button, device.id == currentDevice.id)
        }
        
        // 重新设置WebView
        setupWebView()
        
        // 刷新预览
        refreshPreview()
    }
    
    @SuppressLint("SetJavaScriptEnabled")
    private fun setupWebView() {
        webView.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            databaseEnabled = true
            userAgentString = currentDevice.userAgent
            
            // 设置视口
            loadWithOverviewMode = false
            useWideViewPort = false
        }
        
        webView.webViewClient = object : WebViewClient() {
            override fun onPageFinished(view: WebView?, url: String?) {
                super.onPageFinished(view, url)
                // 计算缩放比例
                calculateScale()
            }
        }
        
        webView.webChromeClient = WebChromeClient()
    }
    
    private fun setupHtmlEditor() {
        htmlEditor.addTextChangedListener { text ->
            // 实时预览（防抖）
            htmlEditor.removeTextChangedListener(this)
            htmlEditor.postDelayed({
                refreshPreview()
                htmlEditor.addTextChangedListener(this)
            }, 500)
        }
    }
    
    private fun loadDefaultHtml() {
        val defaultHtml = """
            <!DOCTYPE html>
            <html>
            <head>
                <meta charset="UTF-8">
                ${currentDevice.getViewportMeta()}
                <title>HTML预览器</title>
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
                    .gradient-box {
                        background: linear-gradient(45deg, #667eea 0%, #764ba2 100%);
                        color: white;
                        padding: 20px;
                        border-radius: 8px;
                        margin: 20px 0;
                    }
                </style>
            </head>
            <body>
                <h1>欢迎使用HTML预览器</h1>
                <p>这是一个简单的HTML预览应用，支持多种设备模式。</p>
                
                <h2>功能特性：</h2>
                <ul>
                    <li>手机模式：390×844</li>
                    <li>平板模式：820×1180</li>
                    <li>电脑模式：1440×900</li>
                </ul>
                
                <div class="gradient-box">
                    <h3>渐变盒子</h3>
                    <p>展示CSS样式能力</p>
                </div>
                
                <table>
                    <tr style="background: #f5f5f5;">
                        <th style="padding: 12px; text-align: left; border: 1px solid #ddd;">设备</th>
                        <th style="padding: 12px; text-align: left; border: 1px solid #ddd;">分辨率</th>
                        <th style="padding: 12px; text-align: left; border: 1px solid #ddd;">用户代理</th>
                    </tr>
                    <tr>
                        <td style="padding: 12px; border: 1px solid #ddd;">手机</td>
                        <td style="padding: 12px; border: 1px solid #ddd;">390×844</td>
                        <td style="padding: 12px; border: 1px solid #ddd;">移动端</td>
                    </tr>
                    <tr style="background: #f9f9f9;">
                        <td style="padding: 12px; border: 1px solid #ddd;">平板</td>
                        <td style="padding: 12px; border: 1px solid #ddd;">820×1180</td>
                        <td style="padding: 12px; border: 1px solid #ddd;">移动端</td>
                    </tr>
                    <tr>
                        <td style="padding: 12px; border: 1px solid #ddd;">电脑</td>
                        <td style="padding: 12px; border: 1px solid #ddd;">1440×900</td>
                        <td style="padding: 12px; border: 1px solid #ddd;">桌面端</td>
                    </tr>
                </table>
            </body>
            </html>
        """.trimIndent()
        
        htmlEditor.setText(defaultHtml)
        refreshPreview()
    }
    
    private fun refreshPreview() {
        val htmlContent = htmlEditor.text.toString()
        val processedHtml = processHtml(htmlContent)
        webView.loadDataWithBaseURL(
            "data:text/html;charset=UTF-8",
            processedHtml,
            "text/html; charset=UTF-8",
            null
        )
    }
    
    private fun processHtml(html: String): String {
        var processed = html.trim()
        
        // 确保有HTML结构
        if (!processed.startsWith("<!DOCTYPE")) {
            processed = "<!DOCTYPE html>\n$processed"
        }
        
        if (!processed.contains("<html")) {
            processed = "<html><head>${currentDevice.getViewportMeta()}</head><body>$processed</body></html>"
        } else {
            // 注入viewport meta标签
            if (!processed.contains("name=\"viewport\"")) {
                processed = processed.replaceFirst(
                    "<head>",
                    "<head>${currentDevice.getViewportMeta()}"
                )
            }
        }
        
        return processed
    }
    
    private fun calculateScale() {
        val containerWidth = webView.width.toFloat()
        val deviceWidth = currentDevice.width.toFloat()
        
        currentScale = if (containerWidth > 0 && deviceWidth > 0) {
            (containerWidth / deviceWidth).coerceAtMost(1.0f)
        } else {
            1.0f
        }
        
        updateScaleInfo()
    }
    
    private fun updateScaleInfo() {
        val scalePercentage = (currentScale * 100).toInt()
        scaleInfo.text = "$scalePercentage% 缩放 - ${currentDevice.name}"
    }
}
