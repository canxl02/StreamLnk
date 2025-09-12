import 'package:flutter/material.dart';
import '../Widgets/CustomButton.dart';
import '../Widgets/NotificationHelper.dart';

class StreamSettingsPage extends StatefulWidget {
  final Function({
    required int width,
    required int height,
    required int fps,
    required int bitrate,
  }) onApply;

  const StreamSettingsPage({super.key, required this.onApply});

  @override
  State<StreamSettingsPage> createState() => _StreamSettingsPageState();
}

class _StreamSettingsPageState extends State<StreamSettingsPage> {
  int selectedWidth = 1280;
  int selectedHeight = 720;
  int selectedFPS = 30;
  int selectedBitrate = 1200000;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          // Alt kısmı siyah
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: MediaQuery.of(context).size.height / 2,
              color: Colors.black,
            ),
          ),
          // Üst kısmı gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFF7AD), // pastel sarı
                  Color(0xFFFFA9F9), // pastel pembe
                ],
              ),
            ),
          ),
          // Ortadaki içerik
          Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  const Text(
                    "Stream Settings",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Resolution
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Resolution: ",
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                      DropdownButton<String>(
                        value: "${selectedWidth}x$selectedHeight",
                        items: const [
                          DropdownMenuItem(value: "1920x1080", child: Text("1080p")),
                          DropdownMenuItem(value: "1280x720", child: Text("720p")),
                          DropdownMenuItem(value: "640x480", child: Text("480p")),
                          DropdownMenuItem(value: "256x144", child: Text("144p")),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            final parts = value.split("x");
                            setState(() {
                              selectedWidth = int.parse(parts[0]);
                              selectedHeight = int.parse(parts[1]);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // FPS
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "FPS: ",
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                      DropdownButton<int>(
                        value: selectedFPS,
                        items: const [
                          DropdownMenuItem(value: 15, child: Text("15")),
                          DropdownMenuItem(value: 30, child: Text("30")),
                          DropdownMenuItem(value: 60, child: Text("60")),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedFPS = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // Bitrate
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Bitrate: ",
                        style: TextStyle(fontSize: 16, color: Colors.black87),
                      ),
                      DropdownButton<int>(
                        value: selectedBitrate,
                        items: const [
                          DropdownMenuItem(value: 500000, child: Text("500 kbps")),
                          DropdownMenuItem(value: 1200000, child: Text("1.2 Mbps")),
                          DropdownMenuItem(value: 2000000, child: Text("2 Mbps")),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              selectedBitrate = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  // Apply Button (soft renk)
                  CustomButton(
                    text: "Apply Settings",
                    onPressed: () {
                      widget.onApply(
                        width: selectedWidth,
                        height: selectedHeight,
                        fps: selectedFPS,
                        bitrate: selectedBitrate,
                      );
                      NotificationHelper.showSnackBar(
                        context,
                        "New settings will apply after restarting the stream",
                      );
                      Navigator.pop(context);
                    },
                    width: screenWidth * 0.8,
                    gradientColors: const [
                      Color(0xFFFFF7AD),
                      Color(0xFFFFA9F9),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
