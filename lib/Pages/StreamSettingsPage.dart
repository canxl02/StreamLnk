import 'package:flutter/material.dart';
import '../Widgets/CustomButton.dart';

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
  int selectedBitrate = 1200000; // 1.2 Mbps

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
              "Stream Settings",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 22,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Çözünürlük
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Resolution: ",
                      style: TextStyle(fontSize: 16, color: Colors.black87)),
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
                  )
                ],
              ),
              const SizedBox(height: 20),

              // FPS
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("FPS: ",
                      style: TextStyle(fontSize: 16, color: Colors.black87)),
                  DropdownButton<int>(
                    value: selectedFPS,
                    items: const [
                      DropdownMenuItem(value: 15, child: Text("15")),
                      DropdownMenuItem(value: 30, child: Text("30")),
                      DropdownMenuItem(value: 60, child: Text("60")),
                    ],
                    onChanged: (value) =>
                    value != null ? setState(() => selectedFPS = value) : null,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Bitrate
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Bitrate: ",
                      style: TextStyle(fontSize: 16, color: Colors.black87)),
                  DropdownButton<int>(
                    value: selectedBitrate,
                    items: const [
                      DropdownMenuItem(value: 500000, child: Text("500 kbps")),
                      DropdownMenuItem(value: 1200000, child: Text("1.2 Mbps")),
                      DropdownMenuItem(value: 2000000, child: Text("2 Mbps")),
                    ],
                    onChanged: (value) =>
                    value != null ? setState(() => selectedBitrate = value) : null,
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // Apply
              CustomButton(
                text: "Apply Settings",
                onPressed: () {
                  widget.onApply(
                    width: selectedWidth,
                    height: selectedHeight,
                    fps: selectedFPS,
                    bitrate: selectedBitrate,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.transparent, // transparan arka plan
                      elevation: 0,
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      duration: const Duration(seconds: 3),
                      content: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black12.withOpacity(0.85), // transparan gri
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text(
                          "New settings will apply after restarting the stream",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  );


                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
