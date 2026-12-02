import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/pelanggan_model.dart';
import '../../services/api_service.dart';
import '../../widgets/app_widgets.dart';
 
class AdminEditPelangganScreen extends StatefulWidget {
  final PelangganModel pelanggan;
 
  const AdminEditPelangganScreen({super.key, required this.pelanggan});
 
  @override
  State<AdminEditPelangganScreen> createState() =>
      _AdminEditPelangganScreenState();
}
 
class _AdminEditPelangganScreenState extends State<AdminEditPelangganScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _usernameController;
  late final TextEditingController _alamatController;
  bool _isSaving = false;
 
  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(text: widget.pelanggan.nama);
    _usernameController =
        TextEditingController(text: widget.pelanggan.username);
    _alamatController =
        TextEditingController(text: widget.pelanggan.alamat ?? '');
  }
 
  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _alamatController.dispose();
    super.dispose();
  }
 
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
 
    setState(() => _isSaving = true);
    try {
      final res = await ApiService.updatePelanggan(
        widget.pelanggan.idPelanggan,
        {
          'nama': _namaController.text.trim(),
          'username': _usernameController.text.trim(),
          'alamat': _alamatController.text.trim(),
          // email & no_hp sengaja tidak dikirim, karena tidak boleh diubah
        },
      );
 
      if (!mounted) return;
 
      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data pelanggan berhasil diperbarui')),
        );
        Navigator.pop(context, true); // true = sinyal supaya list di-refresh
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message']?.toString() ?? 'Gagal menyimpan data'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terjadi kesalahan, coba lagi')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildField(
                        label: 'Nama',
                        controller: _namaController,
                        icon: Icons.badge_outlined,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Nama tidak boleh kosong'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _buildField(
                        label: 'Username',
                        controller: _usernameController,
                        icon: Icons.alternate_email_rounded,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Username tidak boleh kosong'
                                : null,
                      ),
                      const SizedBox(height: 16),
                      _buildField(
                        label: 'Alamat',
                        controller: _alamatController,
                        icon: Icons.location_on_outlined,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
 
                      // ===== FIELD YANG TIDAK BISA DIEDIT =====
                      _buildReadOnlyField(
                        label: 'Email',
                        value: widget.pelanggan.email,
                        icon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 16),
                      _buildReadOnlyField(
                        label: 'No HP',
                        value: widget.pelanggan.noHp ?? '-',
                        icon: Icons.phone_outlined,
                      ),
                      const SizedBox(height: 32),
 
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: AppButton(
                          text: _isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                          onPressed: _isSaving ? null : _simpan,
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
    );
  }
 
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Edit Pelanggan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.textHint, size: 20),
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ],
    );
  }
 
  // Field email & no HP: ditampilkan tapi tidak bisa diketik/diubah
  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.lock_outline_rounded,
                size: 12, color: AppColors.textHint),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.card.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textHint, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
 