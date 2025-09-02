import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(scaffoldBackgroundColor: Colors.transparent),
      home: RtspControlPage(),
    );
  }
}

class RtspControlPage extends StatefulWidget {
  @override
  State<RtspControlPage> createState() => _RtspControlPageState();
}

class _RtspControlPageState extends State<RtspControlPage> {
  static const platform = MethodChannel('com.example.rtsp/method');
  String _status = 'Idle';

  // Tekrarlayan platform invoke metodu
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
      minimumSize: const Size(double.infinity, 50),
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
            // AndroidView: PlatformView üzerinden RTSP video gösterimi
            Expanded(
              flex: 4,
              child: AndroidView(
                viewType: 'rtsp_texture_view',
                layoutDirection: TextDirection.ltr,
                creationParams: {}, // gerekirse parametre ekleyebilirsin
                creationParamsCodec: const StandardMessageCodec(),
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
                      onPressed: () =>
                          _invoke("startRecord", {"path": "/sdcard/myrecord.mp4"}),
                      child: const Text("Start Record"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: buttonStyle,
                      onPressed: () => _invoke("stopRecord"),
                      child: const Text("Stop Record"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: buttonStyle,
                      onPressed: () => _invoke("switchCamera"),
                      child: const Text("Switch Camera"),
                    ),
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
