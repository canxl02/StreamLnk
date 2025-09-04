package com.example.untitled1.services

import android.view.TextureView
import android.widget.Toast
import com.pedro.rtspserver.RtspServerCamera1
import com.pedro.common.ConnectChecker
import com.pedro.rtspserver.server.ClientListener
import com.pedro.rtspserver.server.ServerClient
import com.pedro.encoder.input.video.CameraOpenException
import java.net.NetworkInterface
import java.net.InetAddress

class RtspCameraService(
    private val textureView: TextureView,
    private val connectChecker: ConnectChecker,
    private val context: android.content.Context

) : ClientListener {

    private lateinit var rtspServerCamera1: RtspServerCamera1

    var currentResolution: Pair<Int, Int> = Pair(1280, 720)
    var currentFPS = 30
    var currentBitrate = 1200 * 1024


    fun getStreamUrl(): String {
        return if (::rtspServerCamera1.isInitialized && rtspServerCamera1.isStreaming) {
            val ip = getLocalIpAddress() ?: "127.0.0.1"
            "rtsp://$ip:1935/live/stream1"
        } else ""
    }

    fun isStreaming(): Boolean {
        return ::rtspServerCamera1.isInitialized && rtspServerCamera1.isStreaming
    }


    fun initCamera() {
        rtspServerCamera1 = RtspServerCamera1(textureView, connectChecker, 1935)
        rtspServerCamera1.streamClient.setClientListener(this)

        // Surface hazır olunca preview başlat
        textureView.surfaceTextureListener = object : android.view.TextureView.SurfaceTextureListener {
            override fun onSurfaceTextureAvailable(surface: android.graphics.SurfaceTexture, width: Int, height: Int) {
                try {
                    if (!rtspServerCamera1.isOnPreview) {
                        rtspServerCamera1.startPreview()
                        showToast("Preview started")
                    }
                } catch (e: CameraOpenException) {
                    e.printStackTrace()
                    showToast("Camera open error: ${e.message}")
                }
            }

            override fun onSurfaceTextureSizeChanged(surface: android.graphics.SurfaceTexture, width: Int, height: Int) {}
            override fun onSurfaceTextureDestroyed(surface: android.graphics.SurfaceTexture): Boolean = true
            override fun onSurfaceTextureUpdated(surface: android.graphics.SurfaceTexture) {}
        }
    }


    fun getLocalIpAddress(): String? {
        try {
            val en = NetworkInterface.getNetworkInterfaces()
            while (en.hasMoreElements()) {
                val intf = en.nextElement()
                val addrs = intf.inetAddresses
                while (addrs.hasMoreElements()) {
                    val addr = addrs.nextElement()
                    if (!addr.isLoopbackAddress && addr is InetAddress && addr.address.size == 4) {
                        return addr.hostAddress
                    }
                }
            }
        } catch (ex: Exception) {
            ex.printStackTrace()
        }
        return null
    }


    fun startPreview(): String {
        return if (!rtspServerCamera1.isOnPreview) {
            rtspServerCamera1.startPreview()
            "Preview started"
        } else "Preview already running"
    }

    fun startStream(): String {
        return try {
            rtspServerCamera1.prepareVideo(
                currentResolution.first,
                currentResolution.second,
                currentFPS,
                currentBitrate,
                0,
                90
            )
            if (!rtspServerCamera1.isStreaming) {
                if (rtspServerCamera1.prepareAudio()) {
                    rtspServerCamera1.startStream()
                    // Dinamik IP al ve URL oluştur
                    val ip = getLocalIpAddress() ?: "127.0.0.1"
                    val url = "rtsp://$ip:1935/live/stream1"
                    url // Flutter’a dönecek gerçek yayın URL’si
                } else "Cannot prepare audio"
            } else "Already streaming"
        } catch (e: Exception) {
            e.message ?: "Stream exception"
        }
    }
    

    fun stopStream(): String {
        return if (rtspServerCamera1.isStreaming) {
            rtspServerCamera1.stopStream()
            "Streaming stopped"
        } else "Not streaming"
    }

    fun switchCamera(): String {
        return try {
            rtspServerCamera1.switchCamera()
            "Camera switched"
        } catch (e: CameraOpenException) {
            e.message ?: "Camera error"
        }
    }

    fun setVideoSettings(width: Int, height: Int, fps: Int, bitrate: Int) {
        currentResolution = Pair(width, height)
        currentFPS = fps
        currentBitrate = bitrate

    }


    fun dispose() {
        try {
            if (::rtspServerCamera1.isInitialized) {
                if (rtspServerCamera1.isStreaming) rtspServerCamera1.stopStream()
                if (rtspServerCamera1.isOnPreview) rtspServerCamera1.stopPreview()
            }
        } catch (_: Exception) {}
    }

    private fun runOnUiThread(action: () -> Unit) {
        android.os.Handler(context.mainLooper).post { action() }
    }

    private fun showToast(message: String) {
        runOnUiThread { Toast.makeText(context, message, Toast.LENGTH_SHORT).show() }
    }

    override fun onClientConnected(client: ServerClient) { showToast("Client connected: ${client.getAddress()}") }
    override fun onClientDisconnected(client: ServerClient) { showToast("Client disconnected: ${client.getAddress()}") }
    override fun onClientNewBitrate(bitrate: Long, client: ServerClient) {}
}
