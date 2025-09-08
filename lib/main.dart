
// main.dart: Uygulamanın giriş noktası
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled1/Providers/StreamState.dart';
import 'Pages/RtspControlPage.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StreamState(),
      child: MyApp(),
    ),
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.transparent,
        primarySwatch: Colors.grey,
      ),
      home: const RtspControlPage(), // RTSP kontrol sayfası
    );
  }
}
