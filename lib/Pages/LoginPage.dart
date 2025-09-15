// LoginPage, kullanıcı adı ve şifreyle giriş veya kayıt olma işlemini sağlar.
// Giriş/kayıt başarılı olursa kullanıcı token ve id’si StreamState içine kaydedilir,
// NATS bağlantısı başlatılır, backend’den kullanıcıya ait stream listesi alınır 
// ve kullanıcı kontrol sayfasına yönlendirilir. 
// UI tarafında özel butonlar ve gradient arka plan kullanılmıştır.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled1/Pages/RtspControlPage.dart';
import 'package:untitled1/Widgets/CustomButton.dart';
import '../Providers/StreamState.dart';
import '../Services/AuthService.dart';

class LoginPage extends StatelessWidget {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  LoginPage({super.key});

  Future<void> _handleLogin(BuildContext context) async {
    final result = await _authService.login(
      usernameController.text,
      passwordController.text,
    );

    if (result["success"] == true) {
      final streamState = context.read<StreamState>();
      streamState.jwtToken = result["token"];
      streamState.userId = result["userId"];

      await streamState.fetchUserStreams();
      await streamState.initNats();
      await streamState.initRtsp();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RtspControlPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login Error: ${result["message"]}")),
      );
    }
  }

  Future<void> _handleRegister(BuildContext context) async {
    final result = await _authService.register(
      usernameController.text,
      passwordController.text,
    );

    if (result["success"] == true) {
      final streamState = context.read<StreamState>();
      streamState.jwtToken = result["token"];
      streamState.userId = result["userId"];

      await streamState.fetchUserStreams();
      await streamState.initNats();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RtspControlPage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Register Error: ${result["message"]}")),
      );
    }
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
              Color(0xFFcdffd8),
              Color(0xFF94b9ff),
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/StreamLnk (5)_transparent.png',
                    width: 300,
                    height: 300,
                  ),
                  TextField(
                    controller: usernameController,
                    decoration: _inputDecoration("Username"),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: _inputDecoration("Password"),
                  ),
                  const SizedBox(height: 25),
                  CustomButton(
                    text: "Login",
                    onPressed: () => _handleLogin(context),
                    gradientColors: const [Color(0xFF94b9ff), Color(0xFF0cd8c8)],
                  ),
                  const SizedBox(height: 15),
                  CustomButton(
                    text: "Register",
                    onPressed: () => _handleRegister(context),
                    gradientColors: const [Color(0xFF94b9ff), Color(0xFF0cd8c8)],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black87),
      filled: true,
      fillColor: Colors.white.withOpacity(0.7),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}
