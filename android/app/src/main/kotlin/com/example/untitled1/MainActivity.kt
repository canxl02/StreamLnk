package com.example.untitled1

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
import com.pedro.rtspserver.RtspServerCamera1
import com.pedro.common.ConnectChecker
import com.pedro.rtspserver.server.ClientListener
import com.pedro.rtspserver.server.ServerClient
import com.pedro.encoder.input.video.CameraOpenException

class CameraDemoActivity : FlutterActivity(), ConnectChecker, ClientListener {

    private lateinit var rtspServerCamera1: RtspServerCamera1
    private val textureView: TextureView by lazy { TextureView(this) }

    private val CHANNEL = "com.example.rtsp/method"

    // Video ayarları için default değerler
    var currentResolution: Pair<Int, Int> = Pair(1280, 720)
    var currentFPS = 30
    var currentBitrate = 1200 * 1024 // 1.2 Mbps

    // İzinler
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

        // Flutter tarafında TextureView göstermek için
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("rtsp_texture_view", RtspTextureViewFactory(textureView))

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (!::rtspServerCamera1.isInitialized) {
                result.error("NOT_INITIALIZED", "RTSP camera not initialized or permissions not granted", null)
                return@setMethodCallHandler
            }

            when (call.method) {
                "startPreview" -> {
                    if (!rtspServerCamera1.isOnPreview) {
                        rtspServerCamera1.startPreview()
                        result.success("Preview started")
                    } else result.success("Preview already running")
                }
                "startStream" -> {
                    try {
                        rtspServerCamera1.prepareVideo(
                            currentResolution.first,
                            currentResolution.second,
                            currentFPS,
                            currentBitrate,
                            0, // rotation
                            90 // cameraRotation
                        )
                        if (!rtspServerCamera1.isStreaming) {
                            if (rtspServerCamera1.prepareAudio()) {
                                rtspServerCamera1.startStream()
                                result.success("Streaming started")
                            } else result.error("STREAM_ERROR", "Cannot prepare audio", null)
                        } else result.success("Already streaming")
                    } catch (e: Exception) {
                        result.error("STREAM_EXCEPTION", e.message, null)
                    }
                }
                "stopStream" -> {
                    if (rtspServerCamera1.isStreaming) {
                        rtspServerCamera1.stopStream()
                        result.success("Streaming stopped")
                    } else result.success("Not streaming")
                }
                "switchCamera" -> {
                    try {
                        rtspServerCamera1.switchCamera()
                        result.success("Camera switched")
                    } catch (e: CameraOpenException) {
                        result.error("CAMERA_ERROR", e.message, null)
                    }
                }
                "setVideoSettings" -> {
                    // Flutter'dan gelen video ayarlarını uygula
                    val width = call.argument<Int>("width") ?: 1280
                    val height = call.argument<Int>("height") ?: 720
                    val fps = call.argument<Int>("fps") ?: 30
                    val bitrate = call.argument<Int>("bitrate") ?: 1200 * 1024

                    currentResolution = Pair(width, height)
                    currentFPS = fps
                    currentBitrate = bitrate

                    result.success("Video settings applied")
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun checkPermissions() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val missing = PERMISSIONS.filter {
                ActivityCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
            }
            if (missing.isNotEmpty()) {
                ActivityCompat.requestPermissions(this, missing.toTypedArray(), REQUEST_PERMISSIONS_CODE)
            } else {
                initRtspCamera()
            }
        } else {
            initRtspCamera()
        }
    }

    private fun initRtspCamera() {
        if (!packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)) {
            Toast.makeText(this, "No camera available on this device", Toast.LENGTH_LONG).show()
            return
        }

        rtspServerCamera1 = RtspServerCamera1(textureView, this, 1935)
        rtspServerCamera1.streamClient.setClientListener(this)

        Thread {
            try {
                if (!rtspServerCamera1.isOnPreview) {
                    rtspServerCamera1.startPreview()
                    runOnUiThread { Toast.makeText(this, "Preview started", Toast.LENGTH_SHORT).show() }
                }
            } catch (e: CameraOpenException) {
                e.printStackTrace()
                runOnUiThread { Toast.makeText(this, "Camera open error: ${e.message}", Toast.LENGTH_LONG).show() }
            }
        }.start()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_PERMISSIONS_CODE) {
            if (grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }) {
                initRtspCamera()
            } else {
                Toast.makeText(this, "All permissions are required", Toast.LENGTH_LONG).show()
            }
        }
    }

    // ConnectChecker callbacks
    override fun onConnectionSuccess() { showToast("RTSP Connected") }
    override fun onConnectionFailed(reason: String) {
        showToast("Connection failed: $reason")
        if (::rtspServerCamera1.isInitialized && rtspServerCamera1.isStreaming) rtspServerCamera1.stopStream()
    }
    override fun onConnectionStarted(url: String) {}
    override fun onDisconnect() { showToast("Disconnected") }
    override fun onAuthError() {}
    override fun onAuthSuccess() {}

    // ClientListener
    override fun onClientConnected(client: ServerClient) { showToast("Client connected: ${client.getAddress()}") }
    override fun onClientDisconnected(client: ServerClient) { showToast("Client disconnected: ${client.getAddress()}") }
    override fun onClientNewBitrate(bitrate: Long, client: ServerClient) {}

    private fun showToast(message: String) {
        runOnUiThread { Toast.makeText(this, message, Toast.LENGTH_SHORT).show() }
    }

    override fun onDestroy() {
        try {
            if (::rtspServerCamera1.isInitialized) {
                if (rtspServerCamera1.isStreaming) rtspServerCamera1.stopStream()
                if (rtspServerCamera1.isOnPreview) rtspServerCamera1.stopPreview()
            }
        } catch (e: Exception) { /* ignore */ }
        super.onDestroy()
    }
}
