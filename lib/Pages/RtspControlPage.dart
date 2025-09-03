import 'dart:async'; // Timer için gerekli
import 'package:flutter/material.dart';
import '../Widgets/CustomButton.dart';
import 'StreamSettingsPage.dart';
import '../Services/RtspService.dart';

class RtspControlPage extends StatefulWidget {
  const RtspControlPage({super.key});

  @override
  State<RtspControlPage> createState() => _RtspControlPageState();
}

class _RtspControlPageState extends State<RtspControlPage> {
  final RtspService _rtspService = RtspService(); // SOLID: Servis ayrımı
  String _status = 'Idle';
  late Timer _timer; // Saat güncelleme timer
  String _currentTime = _getFormattedTime(); // Başlangıçta zamanı al

  @override
  void initState() {
    super.initState();
    // Her saniye saati güncelle
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _currentTime = _getFormattedTime();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // Timer’ı iptal et
    super.dispose();
  }

  // Tarih ve saati formatlı olarak döndüren yardımcı fonksiyon
  static String _getFormattedTime() {
    final now = DateTime.now();
    return "${now.year.toString().padLeft(4, '0')}-"
        "${now.month.toString().padLeft(2, '0')}-"
        "${now.day.toString().padLeft(2, '0')} "
        "${now.hour.toString().padLeft(2, '0')}:"
        "${now.minute.toString().padLeft(2, '0')}:"
        "${now.second.toString().padLeft(2, '0')}";
  }

  // RTSP methodlarını çağırmak için yardımcı fonksiyon
  Future<void> _invoke(String method, [Map<String, dynamic>? args]) async {
    final result = await _rtspService.invokeMethod(method, args);
    setState(() => _status = result);
  }

  // Video ayarlarını uygulama
  void _applyVideoSettings({
    required int width,
    required int height,
    required int fps,
    required int bitrate,
  }) {
    _rtspService.setVideoSettings(
      width: width,
      height: height,
      fps: fps,
      bitrate: bitrate,
    );
  }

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
            // RTSP Önizleme oval kenarlı ve üstünde tarih/saat overlay
            SizedBox(
              height: 400, // Sabit yükseklik
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20), // Oval kenar
                child: Stack(
                  children: [
                    // AndroidView: RTSP önizleme
                    Container(
                      color: Colors.black, // Placeholder
                      child: AndroidView(
                        viewType: 'rtsp_texture_view',
                        layoutDirection: TextDirection.ltr,
                      ),
                    ),
                    // Tarih ve saat overlay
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
                          _currentTime,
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
            const SizedBox(height: 10),
            Text(
              "Status: $_status",
              style: const TextStyle(fontSize: 16, color: Colors.white),
            ),
            const SizedBox(height: 10),
            // Kontrol Butonları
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
                            onApply: _applyVideoSettings,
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
