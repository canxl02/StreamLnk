// SplashPage:
// Uygulama açıldığında kullanıcıya 2 saniyelik fade-in animasyonlu bir logo gösterir.
// 5 saniye sonra otomatik olarak LoginPage’e yönlendirir.
// UI’da gradient arka plan ve merkezde logo yer alır.
// Animasyon controller, bellekte sızıntı olmaması için dispose edilir.

import 'package:flutter/material.dart';
import 'LoginPage.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Fade-in animasyonu
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _controller.forward();

    // 5 saniye sonra LoginPage'e yönlendir
    Future.delayed(const Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) =>  LoginPage()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Color(0xFF0cc0df), // #0cc0df
              Color(0xFFffde59), // #ffde59
            ],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _animation,
            child: Image.asset(
              'assets/StreamLnk (3).png',
              width: double.infinity, // genişliği ekran kadar yap
              fit: BoxFit.fitWidth,   // oranı bozmadan genişliği doldur
            ),
          ),
        ),
      ),
    );
  }
}
