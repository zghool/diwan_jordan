package jo.diwan.diwan_jordan

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "jo.diwan/guest_region_preferences",
        ).setMethodCallHandler { call, result ->
            val preferences = getSharedPreferences("guest_region", MODE_PRIVATE)
            when (call.method) {
                "getSelection" -> {
                    val governorateId = preferences.getString("governorateId", null)
                    val subRegionId = preferences.getString("subRegionId", null)
                    if (governorateId == null || subRegionId == null) {
                        result.success(null)
                    } else {
                        result.success(
                            mapOf(
                                "governorateId" to governorateId,
                                "subRegionId" to subRegionId,
                            ),
                        )
                    }
                }
                "saveSelection" -> {
                    val arguments = call.arguments as? Map<*, *>
                    val governorateId = arguments?.get("governorateId") as? String
                    val subRegionId = arguments?.get("subRegionId") as? String
                    if (governorateId.isNullOrBlank() || subRegionId.isNullOrBlank()) {
                        result.error("invalid_selection", "معرف المنطقة غير صالح", null)
                    } else {
                        preferences.edit()
                            .putString("governorateId", governorateId)
                            .putString("subRegionId", subRegionId)
                            .apply()
                        result.success(null)
                    }
                }
                "clearSelection" -> {
                    preferences.edit().clear().apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }
}
