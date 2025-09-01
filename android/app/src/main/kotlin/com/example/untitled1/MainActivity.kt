package com.example.untitled1


import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.TextureView
import android.widget.Toast
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import com.pedro.rtspserver.RtspServerCamera1
import com.pedro.common.ConnectChecker
import com.pedro.rtspserver.server.ClientListener
import com.pedro.rtspserver.server.ServerClient
import com.pedro.encoder.input.video.CameraOpenException

class CameraDemoActivity : FlutterActivity(), ConnectChecker, ClientListener {

    private lateinit var rtspServerCamera1: RtspServerCamera1
    private lateinit var textureView: TextureView
    private val CHANNEL = "com.example.rtsp/method"

    // İzinler ve request code
    private val PERMISSIONS = arrayOf(
        Manifest.permission.CAMERA,
        Manifest.permission.RECORD_AUDIO,
        Manifest.permission.WRITE_EXTERNAL_STORAGE
    )
    private val REQUEST_PERMISSIONS_CODE = 101

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // TextureView oluştur ve setContentView
        textureView = TextureView(this)
        setContentView(textureView)

        // İzinleri kontrol et ve gerekirse iste
        checkPermissions()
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
        rtspServerCamera1 = RtspServerCamera1(textureView, this, 1935)
        rtspServerCamera1.streamClient.setClientListener(this)

        // Flutter MethodChannel
        MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startStream" -> {
                    if (!rtspServerCamera1.isStreaming) {
                        if (rtspServerCamera1.prepareAudio() && rtspServerCamera1.prepareVideo()) {
                            rtspServerCamera1.startStream()
                            result.success("Streaming started")
                        } else result.error("STREAM_ERROR", "Cannot prepare stream", null)
                    } else result.success("Already streaming")
                }
                "stopStream" -> {
                    if (rtspServerCamera1.isStreaming) {
                        rtspServerCamera1.stopStream()
                        result.success("Streaming stopped")
                    } else result.success("Not streaming")
                }
                "startRecord" -> {
                    val path = call.argument<String>("path") ?: "/sdcard/record.mp4"
                    if (!rtspServerCamera1.isRecording) {
                        try {
                            rtspServerCamera1.startRecord(path)
                            result.success("Recording started: $path")
                        } catch (e: Exception) {
                            result.error("RECORD_ERROR", e.message, null)
                        }
                    } else result.success("Already recording")
                }
                "stopRecord" -> {
                    if (rtspServerCamera1.isRecording) {
                        rtspServerCamera1.stopRecord()
                        result.success("Recording stopped")
                    } else result.success("Not recording")
                }
                "switchCamera" -> {
                    try {
                        rtspServerCamera1.switchCamera()
                        result.success("Camera switched")
                    } catch (e: CameraOpenException) {
                        result.error("CAMERA_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_PERMISSIONS_CODE) {
            if (grantResults.all { it == PackageManager.PERMISSION_GRANTED }) {
                initRtspCamera()
            } else {
                Toast.makeText(this, "All permissions are required", Toast.LENGTH_LONG).show()
            }
        }
    }

    // ConnectChecker
    override fun onConnectionSuccess() { showToast("RTSP Connected") }
    override fun onConnectionFailed(reason: String) { showToast("Connection failed: $reason") }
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
}
