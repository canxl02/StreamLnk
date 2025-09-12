import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:untitled1/Pages/RtspControlPage.dart';
import 'package:untitled1/Widgets/CustomButton.dart';
import '../Providers/StreamState.dart';

class LoginPage extends StatelessWidget {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FlutterSecureStorage storage = const FlutterSecureStorage();

  LoginPage({super.key});

  Future<void> _login(BuildContext context) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        "http://10.1.192.180:3000/login",
        data: {
          "username": usernameController.text,
          "password": passwordController.text,
        },
      );

      if (response.statusCode == 200 && response.data["token"] != null) {
  final token = response.data["token"];
  final userId = response.data["userId"].toString();
  final uname = usernameController.text; // burayı ekledik

  await storage.write(key: "token", value: token);
  await storage.write(key: "userId", value: userId);
  await storage.write(key: "username", value: uname); // kaydediyoruz

  final streamState = context.read<StreamState>();
  streamState.jwtToken = token;
  streamState.userId = userId;

  await streamState.fetchUserStreams();
  await streamState.initNats();
  await streamState.initRtsp();

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => const RtspControlPage()),
  );
}

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login Error: $e")),
      );
    }
  }

  Future<void> _register(BuildContext context) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        "http://10.1.192.180:3000/register",
        data: {
          "username": usernameController.text,
          "password": passwordController.text,
        },
      );

      if (response.statusCode == 200 && response.data["token"] != null) {
        final token = response.data["token"];
        final userId = response.data["userId"].toString();

        await storage.write(key: "token", value: token);
        await storage.write(key: "userId", value: userId);
        await storage.write(key: "username", value: usernameController.text);


        final streamState = context.read<StreamState>();
        streamState.jwtToken = token;
        streamState.userId = userId;

        await streamState.fetchUserStreams();
        await streamState.initNats();

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RtspControlPage()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Register Error: $e")),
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
                  // --- Logo ---
                  Image.asset(
                    'assets/StreamLnk (5)_transparent.png',
                    width: 300,
                    height: 300,
                    fit: BoxFit.contain,
                  ),

                  // --- Username Field ---
                  TextField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      labelText: "Username",
                      labelStyle: const TextStyle(color: Colors.black87),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 15),

                  // --- Password Field ---
                  TextField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: "Password",
                      labelStyle: const TextStyle(color: Colors.black87),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    obscureText: true,
                    style: const TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 25),

                  // --- Buttons ---
                  CustomButton(
                    text: "Login",
                    onPressed: () => _login(context),
                    gradientColors: const [
                      Color(0xFF94b9ff),
                      Color(0xFF0cd8c8),
                    ],
                  ),
                  const SizedBox(height: 15),
                  CustomButton(
                    text: "Register",
                    onPressed: () => _register(context),
                    gradientColors: const [
                      Color(0xFF94b9ff),
                      Color(0xFF0cd8c8),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
