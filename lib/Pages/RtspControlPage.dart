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
            // RTSP Önizleme
           /* Expanded(
              flex: 4,
              child: AndroidView(
                viewType: 'rtsp_texture_view',
                layoutDirection: TextDirection.ltr,
              ),
            ), */
             // RTSP Önizleme güvenli şekilde oval kenarlı



SizedBox(
  height: 400, // Sabit yükseklik
  child: ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Container(
      color: Colors.black, // AndroidView öncesi placeholder
      child: AndroidView(
        viewType: 'rtsp_texture_view',
        layoutDirection: TextDirection.ltr,
      ),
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
