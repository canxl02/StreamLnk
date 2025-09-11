import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/StreamState.dart';
import '../Services/RtspService.dart';
import '../Services/AuthService.dart';
import '../Widgets/CustomButton.dart' as widgets;
import '../Widgets/NotificationHelper.dart';
import 'StreamSettingsPage.dart';
import 'LoginPage.dart';
import 'StreamPlayerPage.dart';

class RtspControlPage extends StatefulWidget {
  const RtspControlPage({super.key});

  @override
  State<RtspControlPage> createState() => _RtspControlPageState();
}

class _RtspControlPageState extends State<RtspControlPage> {
  final RtspService rtspService = RtspService();
  final AuthService authService = AuthService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final streamState = context.read<StreamState>();
      await streamState.initRtsp();
    });
  }

  Future<void> _invoke(String method) async {
    final streamState = context.read<StreamState>();

    if (method == "startStream") {
      final result = await rtspService.invokeMethod("startStream");
      if (result.contains("rtsp://")) {
        streamState.setStreaming(true, result);
        streamState.addStreamUrl(result);
        await streamState.addStreamBackend(result);
        await streamState.publishStream(result, true);
        streamState.setStatus("Streaming started");
      } else {
        streamState.setStatus(result);
      }
    } else if (method == "stopStream") {
      final urlToStop = streamState.activeUrl;
      if (urlToStop.isEmpty) return;
      await streamState.publishStream(urlToStop, false);
      streamState.markStreamStopped(urlToStop);
      await streamState.stopStreamBackend(urlToStop);
      streamState.setStreaming(false, urlToStop);
      streamState.setStatus("Streaming stopped");
      await rtspService.invokeMethod("stopStream");
    }
  }

  Future<void> _showStreamUrl() async {
    final streamState = context.read<StreamState>();
    String message;
    if (streamState.isStreaming && streamState.activeUrl.isNotEmpty) {
      message = "Stream URL: ${streamState.activeUrl}";
    } else {
      message = "No active stream";
    }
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

  Future<void> _logout() async {
    await authService.logout();
    final streamState = context.read<StreamState>();
    await streamState.reset();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final streamState = context.watch<StreamState>();
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ Color(0xFFDDF1FF), // soft mavi 
            Color(0xFFFFF7E1), // soft krem 
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // AppBar-like header
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: const Text(
                          "RTSP Control",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 28,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        child: IconButton(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout, color: Colors.white),
                          tooltip: "Logout",
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // AndroidView daha uzun
                Expanded(
                  flex: 6, // önceki 5 idi, daha uzun yaptım
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        const AndroidView(viewType: 'rtsp_texture_view'),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              streamState.currentTime,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Status
                Text(
                  "Status: ${streamState.status}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),

                // Action Buttons
                widgets.CustomButton(
                  text: "Start Stream",
                  onPressed: () => _invoke("startStream"),
                  width: screenWidth * 0.95,
                  gradientColors: const [
                    Color(0xFFA9A9FF),
                    Color(0xFFC8B3FF)
                  ],
                ),
                widgets.CustomButton(
                  text: "Stop Stream",
                  onPressed: () => _invoke("stopStream"),
                  width: screenWidth * 0.95,
                  gradientColors: const [
                    Color(0xFFA9A9FF),
                    Color(0xFFC8B3FF)
                  ],
                ),
                widgets.CustomButton(
                  text: "Show URL",
                  onPressed: _showStreamUrl,
                  width: screenWidth * 0.95,
                  gradientColors: const [
                    Color(0xFFA9A9FF),
                    Color(0xFFC8B3FF)
                  ],
                ),
                widgets.CustomButton(
                  text: "Stream Settings",
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            StreamSettingsPage(onApply: _applyVideoSettings),
                      ),
                    );
                  },
                  width: screenWidth * 0.95,
                  gradientColors: const [
                    Color(0xFFA9A9FF),
                    Color(0xFFC8B3FF)
                  ],
                ),
                const SizedBox(height: 16),

                // Available Streams List
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Available Streams:",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        fontSize: 16),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(8),
                      children: streamState.availableStreams
                          .where((s) => s.isStreaming)
                          .map(
                            (stream) => ListTile(
                              key: ValueKey(stream.url),
                              title: Text(
                                stream.url,
                                style: const TextStyle(color: Colors.black87),
                              ),
                              trailing: const Icon(Icons.play_arrow,
                                  color: Colors.black87),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        StreamPlayerPage(url: stream.url),
                                  ),
                                );
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
