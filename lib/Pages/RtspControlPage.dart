// RtspControlPage:
// Kullanıcıya RTSP streamleri başlatma, durdurma ve izleme imkanı sağlar.
// StreamState üzerinden aktif stream durumu yönetilir.
// Kullanıcı profili, stream ayarları ve logout işlemleri Drawer üzerinden yapılabilir.
// Video player Android native view ile gösterilir.
// UI’da gradient arka plan, özel butonlar ve zaman göstergesi bulunur.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled1/Pages/ProfileEditPage.dart';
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
      await streamState.loadUsername(); // Provider'daki username'i yükle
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
    final streamState = context.watch<StreamState>(); // Provider'ı dinle

    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      endDrawer: Drawer(
        backgroundColor: Colors.white.withOpacity(0.8),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(20)),
        ),
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE8CBD3), Color(0xFFAACDE3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  "Hello, ${streamState.username ?? 'User'}",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.black87),
              title: const Text("Edit Profile"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileEditPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Colors.black87),
              title: const Text("Stream Settings"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          StreamSettingsPage(onApply: _applyVideoSettings)),
                );
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.black87),
              title: const Text("Logout"),
              onTap: _logout,
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8CBD3), Color(0xFFAACDE3)],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Üst bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Welcome, ${streamState.username ?? 'User'}",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Builder(
                      builder: (context) => IconButton(
                        icon:
                            const Icon(Icons.menu, color: Colors.black87, size: 28),
                        onPressed: () {
                          Scaffold.of(context).openEndDrawer();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Video player
                Expanded(
                  flex: 6,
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
                                fontWeight: FontWeight.bold,
                              ),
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
                  gradientColors: const [Color(0xFFD99ABF), Color(0xFF88C2E5)],
                ),
                widgets.CustomButton(
                  text: "Stop Stream",
                  onPressed: () => _invoke("stopStream"),
                  width: screenWidth * 0.95,
                  gradientColors: const [Color(0xFFD99ABF), Color(0xFF88C2E5)],
                ),
                widgets.CustomButton(
                  text: "Show URL",
                  onPressed: _showStreamUrl,
                  width: screenWidth * 0.95,
                  gradientColors: const [Color(0xFFD99ABF), Color(0xFF88C2E5)],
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
                      fontSize: 16,
                    ),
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
                              trailing:
                                  const Icon(Icons.play_arrow, color: Colors.black87),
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
