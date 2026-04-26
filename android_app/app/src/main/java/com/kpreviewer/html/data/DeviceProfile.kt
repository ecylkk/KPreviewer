package com.kpreviewer.html.data

data class DeviceProfile(
    val id: String,
    val name: String,
    val width: Int,
    val height: Int,
    val userAgent: String,
    val isDesktop: Boolean = false
) {
    companion object {
        val devices = listOf(
            DeviceProfile(
                id = "mobile",
                name = "手机",
                width = 390,
                height = 844,
                userAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
                isDesktop = false
            ),
            DeviceProfile(
                id = "tablet",
                name = "平板",
                width = 820,
                height = 1180,
                userAgent = "Mozilla/5.0 (iPad; CPU OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
                isDesktop = false
            ),
            DeviceProfile(
                id = "laptop",
                name = "电脑",
                width = 1440,
                height = 900,
                userAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
                isDesktop = true
            )
        )
        
        fun getById(id: String): DeviceProfile? {
            return devices.find { it.id == id }
        }
        
        fun getDefault(): DeviceProfile {
            return devices.first()
        }
    }
    
    val aspectRatio: Float
        get() = width.toFloat() / height.toFloat()
        
    fun getViewportMeta(): String {
        return "<meta name=\"viewport\" content=\"width=$width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no\">"
    }
}
