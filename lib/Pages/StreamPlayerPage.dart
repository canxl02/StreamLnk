// StreamPlayerPage:
// Verilen URL üzerinden video oynatır ve 6 saniyelik yüklenme süresi boyunca loading spinner gösterir.
// Kullanıcı sağ üstteki çarpı butonuyla videoyu durdurup geri dönebilir.
// VlcPlayerController, video kontrol ve lifecycle yönetimi sağlar.

import 'package:flutter/material.dart';
import 'package:flutter_vlc_player/flutter_vlc_player.dart';

class StreamPlayerPage extends StatefulWidget {
  final String url;

  const StreamPlayerPage({super.key, required this.url});

  @override
  State<StreamPlayerPage> createState() => _StreamPlayerPageState();
}

class _StreamPlayerPageState extends State<StreamPlayerPage> {
  late VlcPlayerController _vlcController;
  bool _isLoading = true;
  DateTime _loadingStart = DateTime.now();

 @override
void initState() {
  super.initState();
  _vlcController = VlcPlayerController.network(
    widget.url,
    hwAcc: HwAcc.full,
    autoPlay: true,
    options: VlcPlayerOptions(),
  );

  _loadingStart = DateTime.now();

  _vlcController.addListener(() async {
    final playing = _vlcController.value.isPlaying;
    final elapsed = DateTime.now().difference(_loadingStart).inSeconds;

    if (playing && _isLoading && elapsed >= 5) {
      setState(() => _isLoading = false);
    }
  });
}

  @override
  void dispose() {
    _vlcController.stop();
    _vlcController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: VlcPlayer(
              controller: _vlcController,
              aspectRatio: 16 / 9,
              placeholder: Container(color: Colors.black),
              virtualDisplay: true,
            ),
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator()),

          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      _vlcController.stop();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
