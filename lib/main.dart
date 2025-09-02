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
        theme: ThemeData(
          scaffoldBackgroundColor: Colors.transparent),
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

  Future<void> _startPreview() async {
    try {
      final result = await platform.invokeMethod('startPreview');
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }


  Future<void> _startStream() async {
    try {
      final result = await platform.invokeMethod('startStream');
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }

  Future<void> _stopStream() async {
    try {
      final result = await platform.invokeMethod('stopStream');
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }

  Future<void> _startRecord() async {
    try {
      final result = await platform.invokeMethod(
          'startRecord', {'path': '/sdcard/myrecord.mp4'});
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }

  Future<void> _stopRecord() async {
    try {
      final result = await platform.invokeMethod('stopRecord');
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }

  Future<void> _switchCamera() async {
    try {
      final result = await platform.invokeMethod('switchCamera');
      setState(() => _status = result);
    } on PlatformException catch (e) {
      setState(() => _status = "Error: ${e.message}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("RTSP Control")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // dikeyde ortala
          crossAxisAlignment: CrossAxisAlignment.center, // yatayda ortala
          children: [
            Text("Status: $_status", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            ElevatedButton(
                onPressed: _startStream, child: const Text("Start Stream")),
            ElevatedButton(
                onPressed: _stopStream, child: const Text("Stop Stream")),
            ElevatedButton(
                onPressed: _startRecord, child: const Text("Start Record")),
            ElevatedButton(
                onPressed: _stopRecord, child: const Text("Stop Record")),
            ElevatedButton(
                onPressed: _switchCamera, child: const Text("Switch Camera")),
            ElevatedButton(
                onPressed: _startPreview, child: const Text("Start Preview")),
          ],
        ),
      ),
    );
  }
}