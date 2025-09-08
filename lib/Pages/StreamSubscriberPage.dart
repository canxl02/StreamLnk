import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/StreamState.dart';
import '../Services/NatsService.dart';
import '../Widgets/NotificationHelper.dart';

class StreamSubscriberPage extends StatefulWidget {
  const StreamSubscriberPage({super.key});

  @override
  State<StreamSubscriberPage> createState() => _StreamSubscriberPageState();
}

class _StreamSubscriberPageState extends State<StreamSubscriberPage> {
  final NatsService natsService = NatsService();

  @override
  void initState() {
    super.initState();
    _initNats();
  }

  void _initNats() async {
    final streamState = context.read<StreamState>();
    await natsService.connect('nats://10.1.192.180:4223');

    natsService.subscribeStreamUrl((msg) {
      final streamState = context.read<StreamState>();
      if (msg.startsWith("STOP:")) {
        final stoppedUrl = msg.substring(5); // "STOP:" kısmını çıkar
        streamState.markStreamStopped(stoppedUrl);
        NotificationHelper.showSnackBar(context, "Stream stopped: $stoppedUrl");
      } else {
        streamState.addStreamUrl(msg);
        NotificationHelper.showSnackBar(context, "New stream available: $msg");
      }
    });
  }

  @override
  void dispose() {
    natsService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final streamState = context.watch<StreamState>();

    // sadece aktif olan streamler
    final activeStreams =
        streamState.availableStreams.where((s) => s.isStreaming).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Subscriber Client"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Available Streams:",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: activeStreams.isEmpty
                  ? const Center(
                      child: Text("No active streams"),
                    )
                  : ListView.builder(
                      itemCount: activeStreams.length,
                      itemBuilder: (context, index) {
                        final stream = activeStreams[index];
                        return ListTile(
                          key: ValueKey(stream.url), // <-- bu çok önemli
                          title: Text(stream.url),
                          trailing: Icon(
                            Icons.circle,
                            color: stream.isStreaming ? Colors.green : Colors.red,
                          ),
                          onTap: () {
                            // opsiyonel: stream seçildiğinde bir şey yap
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
