import 'package:dart_nats/dart_nats.dart';

class NatsService {
  late final Client _client;
  late final Subscription _streamSub;

  bool _connected = false;

  Future<void> connect(String serverUrl) async {
    _client = Client();
    try {
      await _client.connect(Uri.parse(serverUrl), retry: true);
      _connected = true;
      print("Connected to NATS server");
    } catch (e) {
      _connected = false;
      print("Failed to connect to NATS: $e");
    }
  }

  Future<void> publishStreamUrl(String streamUrl) async {
    if (!_connected) return;
    await _client.pubString('rtsp_stream', streamUrl);
  }

  void subscribeStreamUrl(Function(String) onMessage) {
    if (!_connected) return;
    _streamSub = _client.sub('rtsp_stream');
    _streamSub.stream.listen((msg) {
      onMessage(msg.string);
    });
  }

  Future<void> publishStreamStopped(String streamUrl) async {
    if (!_connected) return;
    await _client.pubString('rtsp_stream', "STOP:$streamUrl");
  }

  Future<void> close() async {
    if (!_connected) return;
    _client.unSub(_streamSub);
    await _client.close();
    _connected = false;
  }
}
