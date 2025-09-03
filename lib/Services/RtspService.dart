// RtspService: RTSP ile ilgili tüm MethodChannel işlemlerini merkezi olarak yönetir.
import 'package:flutter/services.dart';

class RtspService {
  static const MethodChannel _platform = MethodChannel('com.example.rtsp/method');

  // Genel MethodChannel çağrısı
  Future<String> invokeMethod(String method, [Map<String, dynamic>? args]) async {
    try {
      final result = await _platform.invokeMethod(method, args);
      return result ?? "No response";
    } on PlatformException catch (e) {
      return "Error: ${e.message}";
    }
  }

  // Video ayarlarını uygulama
  Future<void> setVideoSettings({
    required int width,
    required int height,
    required int fps,
    required int bitrate,
  }) async {
    try {
      await _platform.invokeMethod("setVideoSettings", {
        "width": width,
        "height": height,
        "fps": fps,
        "bitrate": bitrate,
      });
    } on PlatformException catch (e) {
      print("Error applying video settings: ${e.message}");
    }
  }
}
