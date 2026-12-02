import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../widgets/app_widgets.dart';

import '../../core/responsive/responsive.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _noHpController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _alamatController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _noHpController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final data = await ApiService.register(
        nama: _namaController.text.trim(),
        email: _emailController.text.trim(),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        alamat: _alamatController.text.trim(),
        noHp: _noHpController.text.trim(),
      );

      if (!mounted) return;

      if (data['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Registrasi berhasil! Silakan login.'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        final msg = data['message'] ?? 'Registrasi gagal';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg.toString()),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak bisa terhubung ke server.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 500 : double.infinity,
              ),

              padding: EdgeInsets.all(isDesktop ? 40 : 24),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const SizedBox(height: 20),

                    const Text(
                      'Buat Akun Baru',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Daftar untuk mulai reservasi interior',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Nama
                    AppTextField(
                      label: 'Nama Lengkap',
                      hint: 'Masukkan nama lengkap',
                      controller: _namaController,
                      prefixIcon: Icons.person_outline_rounded,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Nama wajib diisi' : null,
                    ),

                    const SizedBox(height: 20),

                    // Email
                    AppTextField(
                      label: 'Email',
                      hint: 'Masukkan email',
                      controller: _emailController,
                      prefixIcon: Icons.email_outlined,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Email wajib diisi' : null,
                    ),

                    const SizedBox(height: 20),

                    // Phone
                    AppTextField(
                      label: 'No HP',
                      hint: 'Masukkan nomor HP',
                      controller: _noHpController,
                      prefixIcon: Icons.phone_outlined,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'No HP wajib diisi' : null,
                    ),

                    const SizedBox(height: 20),

                    //alamat
                    AppTextField(
                      label: 'Alamat',
                      hint: 'Masukkan alamat',
                      controller: _alamatController,
                      prefixIcon: Icons.location_on_outlined,
                      validator: (v) =>
                          v == null || v.isEmpty
                              ? 'alamat wajib diisi'
                              : null,
                    ),

                    const SizedBox(height: 20),

                    //username
                    AppTextField(
                      label: 'Username',
                      hint: 'Masukkan username',
                      controller: _usernameController,
                      prefixIcon: Icons.alternate_email_rounded,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Username wajib diisi'
                          : null,
                    ),

                    const SizedBox(height: 20),
                    // Password
                    AppTextField(
                      label: 'Password',
                      hint: 'Masukkan password',
                      controller: _passwordController,
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      validator: (v) => v == null || v.isEmpty
                          ? 'Password wajib diisi'
                          : null,
                    ),

                    const SizedBox(height: 32),

                    // Button Register
                    AppButton(
                      text: 'Daftar Sekarang',
                      onPressed: _register,
                      isLoading: _isLoading,
                    ),

                    const SizedBox(height: 20),

                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        child: const Text(
                          'Sudah punya akun? Login',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
