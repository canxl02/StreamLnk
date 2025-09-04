package com.example.untitled1.activities
import com.example.untitled1.services.RtspCameraService
import com.example.untitled1.views.RtspTextureViewFactory
import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.TextureView
import android.widget.Toast
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.pedro.common.ConnectChecker

class CameraDemoActivity : FlutterActivity(), ConnectChecker {

    private lateinit var rtspService: RtspCameraService
    private val textureView: TextureView by lazy { TextureView(this) }

    private val CHANNEL = "com.example.rtsp/method"
    private val PERMISSIONS = arrayOf(
        Manifest.permission.CAMERA,
        Manifest.permission.RECORD_AUDIO,
        Manifest.permission.WRITE_EXTERNAL_STORAGE
    )
    private val REQUEST_PERMISSIONS_CODE = 101


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        checkPermissions()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        flutterEngine.platformViewsController.registry.registerViewFactory(
            "rtsp_texture_view",
            RtspTextureViewFactory(textureView)
        )

        rtspService = RtspCameraService(textureView, this, this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startStream" -> result.success(rtspService.startStream())
                "stopStream" -> result.success(rtspService.stopStream())
                "switchCamera" -> result.success(rtspService.switchCamera())
                "setVideoSettings" -> {
                    val width = call.argument<Int>("width") ?: 1280
                    val height = call.argument<Int>("height") ?: 720
                    val fps = call.argument<Int>("fps") ?: 30
                    val bitrate = call.argument<Int>("bitrate") ?: 1200 * 1024
                    rtspService.setVideoSettings(width, height, fps, bitrate)
                    result.success("Video settings applied")
                }
                "getStreamUrl" -> {
                    val url = if (rtspService.isStreaming()) {
                        rtspService.getStreamUrl() // bu fonksiyonu RtspCameraService içinde yazacağız
                    } else ""
                    result.success(url)
                }
                else -> result.notImplemented()
            }
        }

    }

    private fun checkPermissions() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val missing = PERMISSIONS.filter { ActivityCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED }
            if (missing.isNotEmpty()) {
                ActivityCompat.requestPermissions(this, missing.toTypedArray(), REQUEST_PERMISSIONS_CODE)
            } else rtspService.initCamera()
        } else rtspService.initCamera()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_PERMISSIONS_CODE) {
            if (grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }) {
                rtspService.initCamera()
            } else {
                Toast.makeText(this, "All permissions are required", Toast.LENGTH_LONG).show()
            }
        }
    }

    override fun onDestroy() {
        rtspService.dispose()
        super.onDestroy()
    }

    // ConnectChecker
    override fun onConnectionSuccess() { showToast("RTSP Connected") }
    override fun onConnectionFailed(reason: String) { showToast("Connection failed: $reason") }
    override fun onConnectionStarted(url: String) {}
    override fun onDisconnect() { showToast("Disconnected") }
    override fun onAuthError() {}
    override fun onAuthSuccess() {}

    private fun showToast(message: String) { Toast.makeText(this, message, Toast.LENGTH_SHORT).show() }
}
