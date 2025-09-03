import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Widgets/CustomButton.dart';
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
            Expanded(
              flex: 2,
              child: ListView(
                children: [
                  CustomButton(
                    text: "Start Preview",
                    onPressed: () => _invoke("startPreview"),
                  ),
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
                    text: "Stream Settings",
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