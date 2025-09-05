import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StreamDebugPage extends StatefulWidget {
  const StreamDebugPage({super.key});

  @override
  State<StreamDebugPage> createState() => _StreamDebugPageState();
}

class _StreamDebugPageState extends State<StreamDebugPage> {
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  Map<String, String> allValues = {};

  @override
  void initState() {
    super.initState();
    _loadStorage();
  }

  Future<void> _loadStorage() async {
    final values = await storage.readAll();
    setState(() {
      allValues = values;
    });
  }

  Future<void> _clearStorage() async {
    await storage.deleteAll();
    _loadStorage();
  }

  @override
  Widget build(BuildContext context) {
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
          child: Center( // <-- ortalayalım
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center, // <-- hepsini ortalar
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "    Stream Debug",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: Colors.white,
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: _loadStorage,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: _clearStorage,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: allValues.isEmpty
            ? const Center(
          child: Text(
            "No stored values",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        )
            : ListView(
          children: allValues.entries.map((entry) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                title: Text(
                  entry.key,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(entry.value),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
