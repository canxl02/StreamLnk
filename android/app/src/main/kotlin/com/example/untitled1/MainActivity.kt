package com.example.untitled1

//sorunsuz kod
/*


import android.app.Activity
import android.os.Bundle
import android.view.TextureView
import android.widget.Toast
import com.pedro.rtspserver.RtspServerCamera1
import com.pedro.common.ConnectChecker
import com.pedro.rtspserver.server.ClientListener
import com.pedro.rtspserver.server.ServerClient

class CameraDemoActivity : Activity(), ConnectChecker, ClientListener {

    private lateinit var rtspServerCamera1: RtspServerCamera1
    private lateinit var textureView: TextureView

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Basit bir TextureView oluştur
        textureView = TextureView(this)
        setContentView(textureView)

        // RTSP server camera1 initialization
        rtspServerCamera1 = RtspServerCamera1(textureView, this, 1935)
        rtspServerCamera1.streamClient.setClientListener(this)

        // Otomatik preview ve stream başlat
        if (rtspServerCamera1.prepareAudio() && rtspServerCamera1.prepareVideo()) {
            rtspServerCamera1.startPreview()
            rtspServerCamera1.startStream()
            Toast.makeText(this, "Streaming started!", Toast.LENGTH_SHORT).show()
        } else {
            Toast.makeText(this, "Cannot prepare stream", Toast.LENGTH_SHORT).show()
        }
    }

    // ConnectChecker callbacks
    override fun onConnectionSuccess() {
        Toast.makeText(this, "RTSP Connected", Toast.LENGTH_SHORT).show()
    }

    override fun onConnectionFailed(reason: String) {
        Toast.makeText(this, "Connection failed: $reason", Toast.LENGTH_SHORT).show()
    }

    override fun onConnectionStarted(url: String) {}
    override fun onDisconnect() {
        Toast.makeText(this, "Disconnected", Toast.LENGTH_SHORT).show()
    }
    override fun onAuthError() {}
    override fun onAuthSuccess() {}

    // ClientListener callbacks
    override fun onClientConnected(client: ServerClient) {
        Toast.makeText(this, "Client connected: ${client.getAddress()}", Toast.LENGTH_SHORT).show()
    }

    override fun onClientDisconnected(client: ServerClient) {
        Toast.makeText(this, "Client disconnected: ${client.getAddress()}", Toast.LENGTH_SHORT).show()
    }

    override fun onClientNewBitrate(bitrate: Long, client: ServerClient) {}
}

*/

import android.os.Bundle
import android.view.TextureView
import android.widget.Toast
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

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // TextureView oluştur ve setContentView
        textureView = TextureView(this)
        setContentView(textureView)

        // RTSP server camera init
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
