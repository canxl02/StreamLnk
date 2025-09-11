import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'Providers/StreamState.dart';
import 'Pages/LoginPage.dart';
import 'Pages/RtspControlPage.dart';
import 'Pages/SplashPage.dart'; // <- SplashPage ekledik

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StreamState(),
      child: const MyApp(),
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
      initialRoute: '/', // başlangıç SplashPage
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => LoginPage(),
        '/rtspControl': (context) => RtspControlPage(),
      },
    );
  }
}
