import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../services/session_service.dart';
import '../../widgets/app_widgets.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'ubah_password_screen.dart';
 
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
 
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
 
class _ProfileScreenState extends State<ProfileScreen> {
  String _nama = '';
  String _email = '';
  String _userId = '';
  bool _isLoading = true;
 
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }
 
  Future<void> _loadProfile() async {
    _nama = (await SessionService.getUserName()) ?? '-';
    _email = (await SessionService.getUserEmail()) ?? '-';
    _userId = (await SessionService.getUserId()) ?? '-';
    if (mounted) setState(() => _isLoading = false);
  }
 
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Keluar',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
        ),
        content: const Text(
          'Yakin ingin keluar dari akun?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
 
    if (confirm == true) {
      await SessionService.clearSession();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isLoading
            ? const AppLoading()
            : SingleChildScrollView(
                child: Column(
                  children: [
                    // Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primaryDark, AppColors.primary],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(28),
                          bottomRight: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.2),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                            ),
                            child: Center(
                              child: Text(
                                _nama.isNotEmpty ? _nama[0].toUpperCase() : 'U',
                                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(_nama, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text(_email, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('ID: $_userId', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                    ),
 
                    const SizedBox(height: 24),
 
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          _MenuSection(
                            title: 'Akun',
                            items: [
                              _MenuItem(
                                icon: Icons.person_outline_rounded,
                                label: 'Edit Profil',
                                onTap: () async {
                                  final updated = await Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                                  );
                                  // Refresh nama di header kalau ada perubahan
                                  if (updated == true) _loadProfile();
                                },
                              ),
                              _MenuItem(
                                icon: Icons.lock_outline_rounded,
                                label: 'Ubah Password',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const UbahPasswordScreen()),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _MenuSection(
                            title: 'Lainnya',
                            items: [
                              _MenuItem(
                                icon: Icons.info_outline_rounded,
                                label: 'Tentang Aplikasi',
                                onTap: () => showAboutDialog(
                                  context: context,
                                  applicationName: 'CarInterior',
                                  applicationVersion: '1.0.0',
                                  applicationLegalese: '© 2026 CarInterior Services',
                                ),
                              ),
                              _MenuItem(
                                icon: Icons.help_outline_rounded,
                                label: 'Bantuan',
                                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Coming soon')),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
 
                          AppButton(
                            text: 'Keluar',
                            onPressed: _logout,
                            color: AppColors.error,
                            icon: Icons.logout_rounded,
                          ),
 
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
 
class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
 
  const _MenuSection({required this.title, required this.items});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(color: AppColors.textHint, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8),
            ),
          ),
          ...items.map((item) => item),
        ],
      ),
    );
  }
}
 
class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDanger;
 
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
  }) : isDanger = false;
 
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isDanger ? AppColors.error : AppColors.textSecondary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(color: isDanger ? AppColors.error : AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textHint),
          ],
        ),
      ),
    );
  }
}
 