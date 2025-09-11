
import 'package:dart_nats/dart_nats.dart';

class NatsService {
  late final Client _client;
  late final Subscription _sub;
  bool _connected = false;

  Future<void> connect(String serverUrl) async {
    _client = Client();
    try {
      await _client.connect(Uri.parse(serverUrl), retry: true);
      _connected = true;
      print("Connected to NATS");
    } catch (e) {
      _connected = false;
      print("NATS connection failed: $e");
    }
  }

  Future<void> publishStreamUrl(String url) async {
    if (!_connected) return;
    await _client.pubString('rtsp_stream', url);
  }

  Future<void> publishStreamStopped(String url) async {
    if (!_connected) return;
    await _client.pubString('rtsp_stream', "STOP:$url");
  }

  void subscribeStreamUrl(Function(String) onMessage) {
    if (!_connected) return;
    _sub = _client.sub('rtsp_stream');
    _sub.stream.listen((msg) {
      onMessage(msg.string);
    });
  }

  Future<void> close() async {
    if (!_connected) return;
    _client.unSub(_sub);
    await _client.close();
    _connected = false;
  }
}




