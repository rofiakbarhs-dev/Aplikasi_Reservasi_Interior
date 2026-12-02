import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../utils/colors.dart';
import '../../widgets/app_widgets.dart';
import '../admin/admin_dashboard_screen.dart';
import 'register_screen.dart';
import '../../core/responsive/responsive.dart';
import '../navigation/main_navigation_screen.dart';
 
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
 
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
 
class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isAdminMode = false;
 
  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
 
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
 
    setState(() => _isLoading = true);
 
    try {
      final data = _isAdminMode
          ? await ApiService.loginAdmin(
              username: _usernameController.text.trim(),
              password: _passwordController.text,
            )
          : await ApiService.loginPelanggan(
              username: _usernameController.text.trim(),
              password: _passwordController.text,
            );
 
            print("RESPONS SERVER: $data");
 
      if (!mounted) return;
 
      if (data['success'] == true) {
        final user = data['data'];
 
        await SessionService.saveUser(
          id: user['id_pelanggan'] ?? user['id_admin'] ?? '',
          nama: user['nama'] ?? '',
          email: user['email'] ?? '',
          role: _isAdminMode ? 'admin' : 'pelanggan',
        );
 
        if (!mounted) return;
 
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => _isAdminMode
                ? const AdminDashboardScreen()
                : const MainNavigationScreen(),
          ),
        );
      } else {
        _showError(data['message'] ?? 'Login gagal');
      }
    } catch (e) {
      _showError('Tidak bisa terhubung ke server. Cek koneksi kamu.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
 
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 500 : double.infinity,
              ),
              child: Column(
                children: [
                  // ===== HEADER HIJAU =====
                  Container(
                    width: double.infinity,
                    height: isDesktop ? 340 : 280,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryDark,
                          AppColors.primary,
                          AppColors.primaryLight,
                        ],
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Pattern circles
                        Positioned(
                          top: -30,
                          right: -30,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: -20,
                          left: -20,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                        ),
                        // Icon mobil + teks
                        Padding(
                          padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: const Icon(
                                      Icons.directions_car_rounded,
                                      color: Colors.white,
                                      size: 42,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  const Text(
                                    'Apollo Bengkel',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Selamat datang kembali',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isAdminMode
                                    ? 'Masuk sebagai Admin'
                                    : 'Masuk Akun',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isDesktop ? 36 : 28,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
 
                  // ===== FORM =====
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
 
                          AppTextField(
                            label: 'Username',
                            hint: _isAdminMode ? 'username admin' : 'username kamu',
                            controller: _usernameController,
                            prefixIcon: Icons.person_outline_rounded,
                            validator: (v) => v == null || v.isEmpty ? 'Username wajib diisi' : null,
                          ),
 
                          const SizedBox(height: 20),
 
                          AppTextField(
                            label: 'Password',
                            hint: 'Masukkan password',
                            controller: _passwordController,
                            prefixIcon: Icons.lock_outline_rounded,
                            isPassword: true,
                            validator: (v) => v == null || v.isEmpty ? 'Password wajib diisi' : null,
                          ),
 
                          const SizedBox(height: 28),
 
                          AppButton(
                            text: _isAdminMode ? 'Masuk sebagai Admin' : 'Masuk',
                            onPressed: _login,
                            isLoading: _isLoading,
                          ),
 
                          const SizedBox(height: 20),
 
                          if (!_isAdminMode)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Belum punya akun? ',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                                  ),
                                  child: const Text(
                                    'Daftar Sekarang',
                                    style: TextStyle(color: AppColors.accent, fontSize: 14, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
 
                          const SizedBox(height: 16),
 
                          Row(
                            children: [
                              const Expanded(child: Divider(color: AppColors.border)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Text('atau', style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                              ),
                              const Expanded(child: Divider(color: AppColors.border)),
                            ],
                          ),
 
                          const SizedBox(height: 16),
 
                          AppButton(
                            text: _isAdminMode ? 'Masuk sebagai Pelanggan' : 'Login sebagai Admin',
                            onPressed: () {
                              setState(() {
                                _isAdminMode = !_isAdminMode;
                                _usernameController.clear();
                                _passwordController.clear();
                              });
                            },
                            isOutlined: true,
                            icon: _isAdminMode
                                ? Icons.person_outline_rounded
                                : Icons.admin_panel_settings_outlined,
                          ),
 
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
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
 