/*
StreamState sınıfı, uygulamada RTSP yayınlarının durumunu yönetmek için kullanılan merkezi bir provider’dır.
Bu sınıf ChangeNotifier ile çalıştığı için UI'daki widgetlar değişiklikleri otomatik olarak dinleyebilir ve güncellenir.

- availableStreams: Mevcut tüm yayınları tutan liste. Her öğe StreamInfo tipinde.
- jwtToken, userId, _username: Kullanıcı ile ilgili bilgiler ve kimlik doğrulama token'ı.
- _status, _currentTime, _isStreaming, _activeUrl: Aktif yayın durumu ve zaman bilgisi.
- _natsClient, _streamSub, _natsConnected: NATS (publish/subscribe) sistemini yönetmek için kullanılan nesneler.

Kurucu ve init fonksiyonları:
- StreamState(): Provider oluşturulduğunda _init() fonksiyonu çağrılır. 
- _init(): Secure Storage’dan önceki durum yüklenir ve her saniye _currentTime güncellenir. Bu sayede zaman göstergesi UI’da canlı olarak güncellenir.

RTSP yönetimi:
- initRtsp(): Yayın durumunu sıfırlar, storage temizlenir ve provider notifyListeners() ile UI’ya bildirim gönderir.
- reset(): initRtsp’a benzer şekilde durumu temizler, aktif URL sıfırlanır ve tüm stream listesi temizlenir.
- setStreaming(): Aktif yayının durumunu değiştirir ve storage’a kaydeder.
- setStatus(): Yayının durum mesajını değiştirir (örn. "Streaming started").
- addStreamUrl(): Yeni stream URL’sini listeye ekler, varsa tekrar eklemez.
- markStreamStopped(): Yayın durduğunda listeden kaldırır ve aktif URL eşleşiyorsa streaming durumunu kapatır.

Kullanıcı yönetimi:
- loadUsername(): Secure Storage’dan kullanıcı adını yükler ve notifyListeners ile UI’yı günceller.
- setUsername(): Kullanıcı adını değiştirir ve storage’a kaydeder.

Backend entegrasyonu:
- fetchUserStreams(): Kullanıcının mevcut streamlerini backend’den çeker ve listeye ekler.
- addStreamBackend(): Yeni bir stream URL’sini backend’e ekler.
- stopStreamBackend(): Yayın durdurulduğunda backend’e bildirir.

NATS sistemi (gerçek zamanlı bildirimler için):
- initNats(): NATS server’a bağlanır, kullanıcıya özel subject üzerinden yayın ekleme/durdurma mesajlarını dinler.
- publishStream(): Yayın başladığında veya durduğunda NATS ile diğer client’lara bildirir.
- disposeNats(): NATS bağlantısını kapatır ve aboneliği iptal eder.
- _clientUnsub(): NATS subscription’ı güvenli şekilde kaldırır.

Diğer yardımcı fonksiyonlar:
- _getFormattedTime(): Tarih ve saati "YYYY-MM-DD HH:MM:SS" formatında döndürür.
- loadAllValues(): Daha önce saklanmış streaming bilgilerini storage’dan yükler.

Genel olarak, StreamState:
- UI’ya gerçek zamanlı yayın bilgilerini sağlar.
- Backend ve NATS ile senkronizasyonu sağlar.
- Aktif yayını yönetir ve storage ile durumu kalıcı hâle getirir.
*/

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:dart_nats/dart_nats.dart';

class StreamInfo {
  final String url;
  bool isStreaming;
  StreamInfo({required this.url, this.isStreaming = true});
}

class StreamState with ChangeNotifier {
  List<StreamInfo> availableStreams = [];
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  String? jwtToken;
  String? userId;
  String? _username;
  String? get username => _username;

  // NATS
  late  Client _natsClient;
  late  Subscription _streamSub;
  bool _natsConnected = false;

  // Aktif stream durumu
  String _status = 'Idle';
  String _currentTime = _getFormattedTime();
  bool _isStreaming = false;
  String _activeUrl = '';

  String get status => _status;
  String get currentTime => _currentTime;
  bool get isStreaming => _isStreaming;
  String get activeUrl => _activeUrl;

  StreamState() {
    _init();
  }


  Future<void> initRtsp() async {
  availableStreams.clear(); 
  _activeUrl = '';
  _isStreaming = false;

  // Storage temizle (önceki stream bilgileri silinsin)
  await storage.delete(key: "active_stream_url");
  await storage.delete(key: "is_streaming");

  notifyListeners();
  print("RTSP preview initialized (reset state)");
}

Future<void> reset() async {
  await storage.delete(key: "active_stream_url");
  await storage.delete(key: "is_streaming");
  _activeUrl = '';
  _isStreaming = false;
  availableStreams.clear();
  notifyListeners();
}


  Future<void> _init() async {
    // Secure Storage’dan önceki durumu yükle
    await loadAllValues();

    // Zaman göstergesini güncelle
    Timer.periodic(const Duration(seconds: 1), (_) {
      _currentTime = _getFormattedTime();
      notifyListeners();
    });
  }

  static String _getFormattedTime() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')} "
           "${now.hour.toString().padLeft(2,'0')}:${now.minute.toString().padLeft(2,'0')}:${now.second.toString().padLeft(2,'0')}";
  }

  // --- Secure Storage ---
  Future<void> loadAllValues() async {
    _isStreaming = (await storage.read(key: "is_streaming") ?? "false") == "true";
    _activeUrl = await storage.read(key: "active_stream_url") ?? '';
    notifyListeners();
  }

  Future<void> setStreaming(bool streaming, [String url = '']) async {
    _isStreaming = streaming;
    if (url.isNotEmpty) _activeUrl = url;

    await storage.write(key: "is_streaming", value: streaming ? "true" : "false");
    await storage.write(key: "active_stream_url", value: _activeUrl);

    notifyListeners();
  }

  void setStatus(String newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  void addStreamUrl(String url) {
    if (!availableStreams.any((s) => s.url == url)) {
      availableStreams.add(StreamInfo(url: url));
      notifyListeners();
    }
  }

  void markStreamStopped(String url) {
    availableStreams.removeWhere((s) => s.url == url);
    if (_activeUrl == url) setStreaming(false);
    notifyListeners();
  }

  Future<void> loadUsername() async {
    _username = await storage.read(key: "username");
    notifyListeners();
  }

  Future<void> setUsername(String newUsername) async {
    _username = newUsername;
    await storage.write(key: "username", value: newUsername);
    notifyListeners();
  }

  // --- Backend ---
  Future<void> fetchUserStreams() async {
    if (jwtToken == null) return;
    try {
      final response = await Dio().get(
        'http://10.1.192.180:3000/streams',
        options: Options(headers: {"Authorization": "Bearer $jwtToken"}),
      );
      if (response.statusCode == 200) {
        for (var url in response.data['streams']) {
          addStreamUrl(url);
        }
      }
    } catch (e) {
      print("Error fetching streams: $e");
    }
  }

  Future<void> addStreamBackend(String url) async {
    if (jwtToken == null) return;
    try {
      await Dio().post(
        "http://10.1.192.180:3000/addStream",
        data: {"url": url},
        options: Options(headers: {"Authorization": "Bearer $jwtToken"}),
      );
    } catch (e) {
      print("Error adding stream to backend: $e");
    }
  }

  Future<void> stopStreamBackend(String url) async {
    if (jwtToken == null) return;
    try {
      await Dio().post(
        "http://10.1.192.180:3000/stopStream",
        data: {"url": url},
        options: Options(headers: {"Authorization": "Bearer $jwtToken"}),
      );
    } catch (e) {
      print("Error stopping stream at backend: $e");
    }
  }

  // --- NATS ---
  Future<void> initNats() async {
    _natsClient = Client();
    try {
      await _natsClient.connect(Uri.parse("nats://10.1.192.180:4222"), retry: true);
      _natsConnected = true;
      print("Connected to NATS");

      final subject = 'user.$userId.streams';
      _streamSub = _natsClient.sub(subject);
      _streamSub.stream.listen((msg) {
        final data = jsonDecode(String.fromCharCodes(msg.data));
        final action = data['action'];
        final url = data['url'];
        if (action == 'add') addStreamUrl(url);
        if (action == 'stop') markStreamStopped(url);
      });
    } catch (e) {
      print("Failed to connect to NATS: $e");
      _natsConnected = false;
    }
  }

  Future<void> publishStream(String url, bool isStart) async {
    if (!_natsConnected) return;
    final action = isStart ? 'add' : 'stop';
    final subject = 'user.$userId.streams';
    await _natsClient.pubString(subject, jsonEncode({'action': action, 'url': url}));
  }

  Future<void> disposeNats() async {
    if (!_natsConnected) return;
    _clientUnsub();
    await _natsClient.close();
    _natsConnected = false;
  }

  void _clientUnsub() {
    try {
      _natsClient.unSub(_streamSub);
    } catch (_) {}
  }
}
