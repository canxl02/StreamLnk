import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StreamInfo {
  final String url;
  bool isStreaming;

  StreamInfo({required this.url, this.isStreaming = true});
}

class StreamState with ChangeNotifier {
  List<StreamInfo> availableStreams = [];
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  String _status = 'Idle';
  String _currentTime = _getFormattedTime();
  bool _isStreaming = false;
  String _activeUrl = '';
  Map<String, String> allValues = {};

  String get status => _status;
  String get currentTime => _currentTime;
  bool get isStreaming => _isStreaming;
  String get activeUrl => _activeUrl;

  StreamState() {
    _init();
  }

  // Yeni stream ekle
  void addStreamUrl(String url) {
    if (!availableStreams.any((s) => s.url == url)) {
      availableStreams.add(StreamInfo(url: url, isStreaming: true));
      notifyListeners();
    }
  }

  // Stream durduruldu -> işaretle ve sil
  void markStreamStopped(String url) {
    for (var s in availableStreams) {
      if (s.url == url) s.isStreaming = false;
    }
    availableStreams.removeWhere((s) => s.isStreaming == false);
    notifyListeners();
  }

  // Widgetlerde sadece aktif olanları göster
List<StreamInfo> get activeStreams =>
    availableStreams.where((s) => s.isStreaming).toList();

    


/*
  // Kullanıcı bir stream seçtiğinde aktif yap
  void selectStream(String url) {
    _activeUrl = url;
    _isStreaming = true;
    setStatus("Streaming selected: $url");
    notifyListeners();
  }
*/
  Future<void> _init() async {
    await storage.write(key: "is_streaming", value: "false");
    _isStreaming = false;
    _activeUrl = '';
    notifyListeners();

    await loadAllValues();

    Timer.periodic(const Duration(seconds: 1), (_) {
      _currentTime = _getFormattedTime();
      notifyListeners();
    });
  }

  void setStatus(String newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  void setStreaming(bool streaming, [String url = '']) {
    _isStreaming = streaming;
    _activeUrl = url;
    storage.write(key: "is_streaming", value: streaming ? "true" : "false");
    if (url.isNotEmpty) storage.write(key: "active_stream_url", value: url);
    notifyListeners();
  }

  void removeStreamUrl(String url) {
    availableStreams.removeWhere((s) => s.url == url);
    notifyListeners();
  }

  Future<void> resetStream() async {
    _isStreaming = false;
    _status = 'Idle';
    _activeUrl = '';
    await storage.delete(key: "active_stream_url");
    await storage.write(key: "is_streaming", value: "false");
    notifyListeners();
  }

  Future<void> loadAllValues() async {
    allValues = await storage.readAll();
    notifyListeners();
  }

  Future<void> clearAllValues() async {
    await storage.deleteAll();
    await loadAllValues();
  }

  static String _getFormattedTime() {
    final now = DateTime.now();
    return "${now.year.toString().padLeft(4, '0')}-"
           "${now.month.toString().padLeft(2, '0')}-"
           "${now.day.toString().padLeft(2, '0')} "
           "${now.hour.toString().padLeft(2, '0')}:"
           "${now.minute.toString().padLeft(2, '0')}:"
           "${now.second.toString().padLeft(2, '0')}";
  }
}
