// RtspService: Flutter ile native RTSP fonksiyonları arasında köprü görevi görür.
// invokeMethod ile start/stop gibi komutlar gönderilir,
// setVideoSettings ile çözünürlük, fps ve bitrate ayarları yapılır,
// getStreamUrl ile aktif stream URL’si alınır. Hatalar yakalanır ve mesaj olarak döner.

import 'package:flutter/services.dart';

class RtspService {
  static const MethodChannel _platform =
      MethodChannel('com.example.rtsp/method');


//Herhangi bir RTSP komutunu native tarafına çağırmak için genel bir method.
  Future<String> invokeMethod(String method,
      [Map<String, dynamic>? args]) async {
    try {
      final result = await _platform.invokeMethod(method, args);
      return result ?? "No response";
    } on PlatformException catch (e) {
      return "Error: ${e.message}";
    }
  }

  Future<String> setVideoSettings({
    required int width,
    required int height,
    required int fps,
    required int bitrate,
  }) async {
    try {
      final result = await _platform.invokeMethod("setVideoSettings", {
        "width": width,
        "height": height,
        "fps": fps,
        "bitrate": bitrate,
      });
      return result ?? "Settings applied";
    } on PlatformException catch (e) {
      return "Error applying video settings: ${e.message}";
    }
  }

  Future<String> getStreamUrl() async {
  try {
    final result = await _platform.invokeMethod("getStreamUrl");
    return result ?? "";
  } on PlatformException {
    return "";
  }
}

}

