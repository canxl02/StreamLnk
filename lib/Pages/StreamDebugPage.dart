import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled1/Providers/StreamState.dart';

class StreamDebugPage extends StatelessWidget {
  const StreamDebugPage({super.key});

  @override
  Widget build(BuildContext context) {
    final streamState = context.watch<StreamState>();

    return Scaffold(
      backgroundColor: Colors.grey.shade400,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade800,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "Stream Debug",
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: streamState.loadAllValues,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: streamState.clearAllValues,
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: streamState.allValues.isEmpty
            ? const Center(
                child: Text("No stored values",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              )
            : ListView(
                children: streamState.allValues.entries.map((entry) {
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(entry.value),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }
}
