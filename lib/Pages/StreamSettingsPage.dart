import 'package:flutter/material.dart';
import '../Widgets/CustomButton.dart';

class StreamSettingsPage extends StatefulWidget {
  final Function(int width, int height, int fps, int bitrate) onApply;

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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Resolution
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Resolution: ",
                      style: TextStyle(fontSize: 16, color: Colors.black87)),
                  DropdownButton<String>(
                    value: "${selectedWidth}x$selectedHeight",
                    items: const [
                      DropdownMenuItem(
                          value: "1920x1080", child: Text("1080p")),
                      DropdownMenuItem(
                          value: "1280x720", child: Text("720p")),
                      DropdownMenuItem(
                          value: "640x480", child: Text("480p")),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        var parts = value.split("x");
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
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedFPS = value);
                      }
                    },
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
                      DropdownMenuItem(
                          value: 1200000, child: Text("1.2 Mbps")),
                      DropdownMenuItem(value: 2000000, child: Text("2 Mbps")),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedBitrate = value);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 30),

              CustomButton(
                text: "Apply Settings",
                onPressed: () {
                  widget.onApply(
                    selectedWidth,
                    selectedHeight,
                    selectedFPS,
                    selectedBitrate,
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
