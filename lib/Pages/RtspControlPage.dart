import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled1/Pages/StreamDebugPage.dart';
import 'package:untitled1/Pages/StreamSettingsPage.dart';
import 'package:untitled1/Providers/StreamState.dart';
import 'package:untitled1/Widgets/NotificationHelper.dart';
import '../Widgets/CustomButton.dart';
import '../Services/RtspService.dart';

class RtspControlPage extends StatelessWidget {
  const RtspControlPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rtspService = RtspService();
    final streamState = context.watch<StreamState>();

    Future<void> _invoke(String method) async {
      final result = await rtspService.invokeMethod(method);
      if (method == "startStream") {
        if (result.contains("rtsp://")) {
          streamState.setStreaming(true, result);
          streamState.setStatus("Streaming started");
        } else {
          streamState.setStatus(result);
        }
      } else if (method == "stopStream") {
        streamState.setStreaming(false);
        streamState.setStatus("Streaming stopped");
      } else {
        streamState.setStatus(result);
      }
    }

    Future<void> _showStreamUrl() async {
  String message = (!streamState.isStreaming || streamState.activeUrl.isEmpty)
      ? "No active stream"
      : "Stream URL: ${streamState.activeUrl}";

  // NotificationHelper kullan
  NotificationHelper.showSnackBar(context, message);
}


    void _applyVideoSettings({
      required int width,
      required int height,
      required int fps,
      required int bitrate,
    }) {
      rtspService.setVideoSettings(
        width: width,
        height: height,
        fps: fps,
        bitrate: bitrate,
      );
    }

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
                  fontWeight: FontWeight.bold, fontSize: 25, color: Colors.white),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔹 Video Preview
            SizedBox(
              height: 500,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    // AndroidView ile TextureView ekliyoruz
                    const AndroidView(
                      viewType: 'rtsp_texture_view',
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          streamState.currentTime,
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Status: ${streamState.status}",
              style: const TextStyle(
                  fontSize: 16, color: Colors.black, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: [
                  CustomButton(text: "Start Stream", onPressed: () => _invoke("startStream")),
                  CustomButton(text: "Stop Stream", onPressed: () => _invoke("stopStream")),
                  CustomButton(text: "Switch Camera", onPressed: () => _invoke("switchCamera")),
                  CustomButton(text: "Show URL", onPressed: _showStreamUrl),
                  CustomButton(
                    text: "Stream Settings",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StreamSettingsPage(onApply: _applyVideoSettings),
                        ),
                      );
                    },
                  ),
                  CustomButton(
                    text: "Debug Storage",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StreamDebugPage()),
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
