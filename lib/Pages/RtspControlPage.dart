import 'dart:async';
import 'package:flutter/material.dart';
import '../Widgets/CustomButton.dart';
import 'StreamDebugPage.dart';
import 'StreamSettingsPage.dart';
import '../Services/RtspService.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RtspControlPage extends StatefulWidget {
  const RtspControlPage({super.key});

  @override
  State<RtspControlPage> createState() => _RtspControlPageState();
}

class _RtspControlPageState extends State<RtspControlPage> {
  final RtspService _rtspService = RtspService();
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  String _status = 'Idle';
  late Timer _timer;
  String _currentTime = _getFormattedTime();

  @override
  void initState() {
    super.initState();

    //Yayın durumunu uygulama açılır açılmaz resetle
    _resetStreamState();

    // Mevcut zaman güncelleme timer'ı
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _currentTime = _getFormattedTime();
      });
    });
  }

// Reset fonksiyonu
  Future<void> _resetStreamState() async {
    await secureStorage.write(key: "is_streaming", value: "false");
    //await secureStorage.delete(key: "active_stream_url");
  }


  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  static String _getFormattedTime() {
    final now = DateTime.now();
    return "${now.year.toString().padLeft(4, '0')}-"
        "${now.month.toString().padLeft(2, '0')}-"
        "${now.day.toString().padLeft(2, '0')} "
        "${now.hour.toString().padLeft(2, '0')}:"
        "${now.minute.toString().padLeft(2, '0')}:"
        "${now.second.toString().padLeft(2, '0')}";
  }

  Future<void> _invoke(String method, [Map<String, dynamic>? args]) async {
    final result = await _rtspService.invokeMethod(method, args);

    if (method == "startStream") {
      if (result != null && result.contains("rtsp://")) {
        await secureStorage.write(key: "active_stream_url", value: result);
        await secureStorage.write(key: "is_streaming", value: "true");
        setState(() => _status = "Streaming started");
      } else {
        setState(() => _status = result);
      }
    } else if (method == "stopStream") {
      await secureStorage.write(key: "is_streaming", value: "false");
      setState(() => _status = "Streaming stopped");
    } else {
      setState(() => _status = result);
    }
  }

  void _applyVideoSettings({
    required int width,
    required int height,
    required int fps,
    required int bitrate,
  }) {
    _rtspService.setVideoSettings(
      width: width,
      height: height,
      fps: fps,
      bitrate: bitrate,
    );
  }

  Future<void> _showStreamUrl() async {
    String? url = await secureStorage.read(key: "active_stream_url");
    String? isStreaming = await secureStorage.read(key: "is_streaming");

    String message;
    if (url == null || url.isEmpty || isStreaming != 'true') {
      message = "No active stream";
    } else {
      message = "Stream URL: $url";
    }

    _showNotification(message);
  }

  void _showNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 3),
        content: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black12.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(message, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade400,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade800,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: const Center(
            child: Text(
              "RTSP Control",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(
              height: 500,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(
                      color: Colors.black,
                      child: AndroidView(
                        viewType: 'rtsp_texture_view',
                        layoutDirection: TextDirection.ltr,
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _currentTime,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Status: $_status",
              style: const TextStyle(
                  fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              flex: 2,
              child: ListView(
                children: [
                  CustomButton(
                    text: "Start Stream",
                    onPressed: () => _invoke("startStream"),
                  ),
                  CustomButton(
                    text: "Stop Stream",
                    onPressed: () => _invoke("stopStream"),
                  ),
                  CustomButton(
                    text: "Switch Camera",
                    onPressed: () => _invoke("switchCamera"),
                  ),
                  CustomButton(
                    text: "Show URL",
                    onPressed: _showStreamUrl,
                  ),
                  CustomButton(
                    text: "Stream Settings",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StreamSettingsPage(
                            onApply: _applyVideoSettings,
                          ),
                        ),
                      );
                    },
                  ),
                  // RtspControlPage.dart içindeki ListView’e ekle
                  CustomButton(
                    text: "Debug Storage",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StreamDebugPage(),
                        ),
                      );
                    },
                  ),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
