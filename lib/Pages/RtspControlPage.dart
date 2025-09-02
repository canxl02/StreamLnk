import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'StreamSettingsPage.dart';


class RtspControlPage extends StatefulWidget {
  @override
  State<RtspControlPage> createState() => _RtspControlPageState();
}

class _RtspControlPageState extends State<RtspControlPage> {
  static const platform = MethodChannel('com.example.rtsp/method');
  String _status = 'Idle';

  // Video Settings
  String _resolution = "720p";
  final resolutions = ["480p", "720p", "1080p"];
  double _fps = 30;
  double _bitrate = 2000; // kbps

  Future<void> _invoke(String method, [Map<String, dynamic>? args]) async {
    try {
      final result = await platform.invokeMethod(method, args);
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.grey[600],
      foregroundColor: Colors.white,
    );

    return Scaffold(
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
              "RTSP Control & Settings",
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
            // RTSP Preview
            Expanded(
              flex: 4,
              child: AndroidView(
                viewType: 'rtsp_texture_view',
                layoutDirection: TextDirection.ltr,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Status: $_status",
              style: const TextStyle(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 10),

            // Video Settings
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Resolution
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Resolution", style: TextStyle(color: Colors.white)),
                    DropdownButton<String>(
                      value: _resolution,
                      items: resolutions
                          .map((res) => DropdownMenuItem(value: res, child: Text(res)))
                          .toList(),
                      onChanged: (value) {
                        setState(() => _resolution = value!);
                        _invoke("setResolution", {"resolution": _resolution});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                // FPS
                Text("FPS: ${_fps.toInt()}", style: const TextStyle(color: Colors.white)),
                Slider(
                  value: _fps,
                  min: 15,
                  max: 60,
                  divisions: 9,
                  onChanged: (value) {
                    setState(() => _fps = value);
                    _invoke("setFPS", {"fps": _fps.toInt()});
                  },
                ),
                const SizedBox(height: 5),
                // Bitrate
                Text("Bitrate: ${_bitrate.toInt()} kbps", style: const TextStyle(color: Colors.white)),
                Slider(
                  value: _bitrate,
                  min: 500,
                  max: 5000,
                  divisions: 9,
                  onChanged: (value) {
                    setState(() => _bitrate = value);
                    _invoke("setBitrate", {"bitrate": _bitrate.toInt()});
                  },
                ),
              ],
            ),

            const SizedBox(height: 10),
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ElevatedButton(
                      style: buttonStyle,
                      onPressed: () => _invoke("startPreview"),
                      child: const Text("Start Preview"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: buttonStyle,
                      onPressed: () => _invoke("startStream"),
                      child: const Text("Start Stream"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: buttonStyle,
                      onPressed: () => _invoke("stopStream"),
                      child: const Text("Stop Stream"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: buttonStyle,
                      onPressed: () => _invoke("switchCamera"),
                      child: const Text("Switch Camera"),

                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StreamSettingsPage(
                              onApply: (width, height, fps, bitrate) async {
                                try {
                                  await platform.invokeMethod("setVideoSettings", {
                                    "width": width,
                                    "height": height,
                                    "fps": fps,
                                    "bitrate": bitrate,
                                  });
                                } on PlatformException catch (e) {
                                  print("Error applying settings: ${e.message}");
                                }
                              },
                            ),
                          ),
                        );
                      },
                      child: const Text("Stream Settings"),
                    )

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}