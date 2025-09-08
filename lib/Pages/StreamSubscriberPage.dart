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
      if (msg.startsWith("STOP:")) {
        final stoppedUrl = msg.replaceFirst("STOP:", "");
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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Subscriber Client"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "Available Streams:",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: streamState.availableStreams.length,
                itemBuilder: (context, index) {
                  final stream = streamState.availableStreams[index];
                  return ListTile(
                    title: Text(stream.url),
                    trailing: stream.isStreaming
                        ? const Icon(Icons.circle, color: Colors.green)
                        : const Icon(Icons.stop, color: Colors.red),
                    onTap: () => streamState.selectStream(stream.url),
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
