import 'package:flutter/services.dart';
import 'package:dio/dio.dart';

class RtspService {
  static const MethodChannel _platform =
      MethodChannel('com.example.rtsp/method');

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

