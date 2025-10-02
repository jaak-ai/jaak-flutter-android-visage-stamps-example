package com.example.example_visage_stamps

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val STAMPS_CHANNEL = "com.example.stamps/channel"
    private val VISAGE_CHANNEL = "com.example.visage/channel"

    private val STAMPS_REQUEST_CODE = 1001
    private val VISAGE_REQUEST_CODE = 1002

    private var pendingStampsResult: MethodChannel.Result? = null
    private var pendingVisageResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Channel para Stamps SDK
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STAMPS_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startStampsCapture" -> {
                    try {
                        pendingStampsResult = result
                        val documentType = call.argument<Int>("documentType") ?: 1
                        val intent = Intent(this, StampsActivity::class.java)
                        intent.putExtra("documentType", documentType)
                        startActivityForResult(intent, STAMPS_REQUEST_CODE)
                    } catch (e: Exception) {
                        result.error("STAMPS_ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // Channel para Visage SDK
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VISAGE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startVisageDetection" -> {
                    try {
                        pendingVisageResult = result
                        val intent = Intent(this, VisageActivity::class.java)
                        startActivityForResult(intent, VISAGE_REQUEST_CODE)
                    } catch (e: Exception) {
                        result.error("VISAGE_ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        when (requestCode) {
            STAMPS_REQUEST_CODE -> {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val resultMap = HashMap<String, String?>()
                    resultMap["typeProcess"] = data.getStringExtra("typeProcess")
                    resultMap["frontOriginalUri"] = data.getStringExtra("frontOriginalUri")
                    resultMap["frontCropUri"] = data.getStringExtra("frontCropUri")
                    resultMap["backOriginalUri"] = data.getStringExtra("backOriginalUri")
                    resultMap["backCropUri"] = data.getStringExtra("backCropUri")
                    pendingStampsResult?.success(resultMap)
                } else {
                    val error = data?.getStringExtra("error") ?: "User cancelled"
                    pendingStampsResult?.error("STAMPS_ERROR", error, null)
                }
                pendingStampsResult = null
            }
            VISAGE_REQUEST_CODE -> {
                if (resultCode == Activity.RESULT_OK && data != null) {
                    val resultMap = HashMap<String, String?>()
                    resultMap["typeProcess"] = data.getStringExtra("typeProcess")
                    resultMap["videoUri"] = data.getStringExtra("videoUri")
                    pendingVisageResult?.success(resultMap)
                } else {
                    val error = data?.getStringExtra("error") ?: "User cancelled"
                    pendingVisageResult?.error("VISAGE_ERROR", error, null)
                }
                pendingVisageResult = null
            }
        }
    }
}
