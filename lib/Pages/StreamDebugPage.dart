import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Providers/StreamState.dart';

class StreamDebugPage extends StatelessWidget {
  const StreamDebugPage({super.key});

  @override
  Widget build(BuildContext context) {
    final streamState = context.watch<StreamState>();

    return Scaffold(
      appBar: AppBar(title: const Text("Debug Streams")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text("Current Time: ${streamState.currentTime}"),
            Text("Status: ${streamState.status}"),
            Text("Active URL: ${streamState.activeUrl}"),
            const SizedBox(height: 20),
            const Text("Available Streams:", style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
                itemCount: streamState.availableStreams.length,
                itemBuilder: (_, index) {
                  final s = streamState.availableStreams[index];
                  return ListTile(
                    title: Text(s.url),
                    trailing: Icon(
                      s.isStreaming ? Icons.check_circle : Icons.stop_circle,
                      color: s.isStreaming ? Colors.green : Colors.red,
                    ),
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
