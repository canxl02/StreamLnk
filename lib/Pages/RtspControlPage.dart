import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled1/Pages/StreamDebugPage.dart';
import 'package:untitled1/Pages/StreamSettingsPage.dart';
import 'package:untitled1/Providers/StreamState.dart';
import 'package:untitled1/Widgets/NotificationHelper.dart';
import '../Widgets/CustomButton.dart';
import '../Services/RtspService.dart';
import '../Services/NatsService.dart';

class RtspControlPage extends StatefulWidget {
  const RtspControlPage({super.key});

  @override
  State<RtspControlPage> createState() => _RtspControlPageState();
}

class _RtspControlPageState extends State<RtspControlPage> {
  final RtspService rtspService = RtspService();
  final NatsService natsService = NatsService();

  @override
  void initState() {
    super.initState();

    // NATS server'a bağlan ve abone ol
    natsService.connect('nats://10.1.192.180:4223').then((_) {
      natsService.subscribeStreamUrl((streamUrl) {
        final streamState = context.read<StreamState>();
        if (streamUrl.startsWith("STOP:")) {
          final stoppedUrl = streamUrl.substring(5); // STOP: kısmını çıkar
          streamState.markStreamStopped(stoppedUrl);
          NotificationHelper.showSnackBar(context, "Stream stopped: $stoppedUrl");
        } else {
          streamState.addStreamUrl(streamUrl);
          NotificationHelper.showSnackBar(context, "New stream available: $streamUrl");
        }
      });
    });
  }

  Future<void> _invoke(String method) async {
    final streamState = context.read<StreamState>();
    final result = await rtspService.invokeMethod(method);

    if (method == "startStream") {
      if (result.contains("rtsp://")) {
        streamState.setStreaming(true, result);

        // Eğer listede yoksa ekle
        if (!streamState.availableStreams.any((s) => s.url == result)) {
          streamState.addStreamUrl(result);
        } else {
          // varsa aktif yap
          for (var s in streamState.availableStreams) {
            if (s.url == result) s.isStreaming = true;
          }
          streamState.notifyListeners();
        }

        streamState.setStatus("Streaming started");
        await natsService.publishStreamUrl(result);
      } else {
        streamState.setStatus(result);
      }
    } else if (method == "stopStream") {
    final urlToStop = streamState.activeUrl; // önce kaydet
    streamState.setStreaming(false);
    streamState.setStatus("Streaming stopped");

    if (urlToStop.isNotEmpty) {
        await natsService.publishStreamStopped(urlToStop);
        streamState.markStreamStopped(urlToStop);
    }
}

  }

  Future<void> _showStreamUrl() async {
    final streamState = context.read<StreamState>();
    String message = (!streamState.isStreaming || streamState.activeUrl.isEmpty)
        ? "No active stream"
        : "Stream URL: ${streamState.activeUrl}";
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

  @override
  void dispose() {
    natsService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streamState = context.watch<StreamState>();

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
            SizedBox(
              height: 300,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    const AndroidView(viewType: 'rtsp_texture_view'),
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
                  const SizedBox(height: 20),
                  const Text(
                    "Available Streams:",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...streamState.availableStreams.map((stream) => ListTile(
                    key: ValueKey(stream.url),
                    title: Text(stream.url),
                    trailing: Icon(
                      stream.isStreaming ? Icons.check : Icons.stop,
                      color: stream.isStreaming ? Colors.green : Colors.red,
                    ),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
