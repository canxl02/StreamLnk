// ProfileEditPage:
// Kullanıcının kullanıcı adı ve şifresini değiştirmesini sağlayan sayfa.
// Açılırken mevcut kullanıcı adı Provider’dan alınıp TextField’a doldurulur.
// Güncelle butonuna basıldığında backend’e istek atılır, işlem süresince loading göstergesi gösterilir.
// İşlem başarılı olursa SnackBar ile mesaj gösterilir ve şifre alanı temizlenir.
// UI tarafında gradient arka plan, özel buton ve geri dönme ikonu kullanılmıştır.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../Services/AuthService.dart';
import '../Widgets/CustomButton.dart';
import '../Providers/StreamState.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final AuthService authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentUsername();
  }

  Future<void> _loadCurrentUsername() async {
    final streamState = context.read<StreamState>();
    await streamState.loadUsername(); // Provider’dan yükle
    _usernameController.text = streamState.username ?? '';
  }

  Future<void> _updateProfile() async {
    setState(() => _isLoading = true);

    final streamState = context.read<StreamState>();

    try {
      final result = await authService.updateProfile(
        username: _usernameController.text.isNotEmpty
            ? _usernameController.text
            : null,
        password: _passwordController.text.isNotEmpty
            ? _passwordController.text
            : null,
        streamState: streamState, // Provider referansı veriyoruz
      );

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(result['message'] ?? "Profile updated successfully")),
        );
        _passwordController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? "Update failed")),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Update failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE8CBD3), Color(0xFFAACDE3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back,
                      color: Colors.black87, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Edit Username",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.7),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          "Edit Password",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white.withOpacity(0.7),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          obscureText: true,
                        ),
                        const SizedBox(height: 24),
                        Center(
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : CustomButton(
                                  text: "Update Profile",
                                  onPressed: _updateProfile,
                                  gradientColors: const [
                                    Color(0xFFD99ABF),
                                    Color(0xFF88C2E5)
                                  ],
                                  width:
                                      MediaQuery.of(context).size.width * 0.9,
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
