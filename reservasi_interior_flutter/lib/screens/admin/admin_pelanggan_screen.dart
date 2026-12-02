import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/pelanggan_model.dart';
import '../../services/api_service.dart';
import '../../widgets/app_widgets.dart';
import 'admin_edit_pelanggan_screen.dart';
 
class AdminPelangganScreen extends StatefulWidget {
  const AdminPelangganScreen({super.key});
 
  @override
  State<AdminPelangganScreen> createState() => _AdminPelangganScreenState();
}
 
class _AdminPelangganScreenState extends State<AdminPelangganScreen> {
  List<PelangganModel> _pelangganList = [];
  List<PelangganModel> _filteredList = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
 
  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_onSearchChanged);
  }
 
  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }
 
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getAllPelanggan();
      if (mounted && res['success'] == true) {
        final list = (res['data'] as List)
            .map((e) => PelangganModel.fromJson(e))
            .toList();
        setState(() {
          _pelangganList = list;
          _filteredList = list;
          _isLoading = false;
        });
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }
 
  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _filteredList = query.isEmpty
          ? _pelangganList
          : _pelangganList.where((p) {
              return p.nama.toLowerCase().contains(query) ||
                  p.email.toLowerCase().contains(query) ||
                  p.username.toLowerCase().contains(query) ||
                  (p.noHp ?? '').toLowerCase().contains(query);
            }).toList();
    });
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            _buildSearchBar(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : _filteredList.isEmpty
                      ? EmptyState(
                          title: _pelangganList.isEmpty
                              ? 'Belum ada pelanggan'
                              : 'Tidak ditemukan',
                          subtitle: _pelangganList.isEmpty
                              ? 'Pelanggan akan muncul di sini setelah mendaftar'
                              : 'Coba kata kunci lain',
                          icon: Icons.people_outline_rounded,
                        )
                      : RefreshIndicator(
                          color: AppColors.accent,
                          backgroundColor: AppColors.card,
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: _filteredList.length,
                            itemBuilder: (context, index) {
                              return _PelangganCard(
                                pelanggan: _filteredList[index],
                                onTap: () async {
                                  final updated = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AdminEditPelangganScreen(
                                        pelanggan: _filteredList[index],
                                      ),
                                    ),
                                  );
                                  if (updated == true) {
                                    _loadData();
                                  }
                                },
                              );
                            },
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
                'Kelola Pelanggan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 46),
            child: Text(
              '${_pelangganList.length} pelanggan terdaftar',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: TextField(
          controller: _searchController,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
          decoration: const InputDecoration(
            hintText: 'Cari nama, email, atau username...',
            hintStyle: TextStyle(color: AppColors.textHint, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded,
                color: AppColors.textHint, size: 20),
            border: InputBorder.none,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
        ),
      ),
    );
  }
}
 
class _PelangganCard extends StatelessWidget {
  final PelangganModel pelanggan;
  final VoidCallback onTap;
 
  const _PelangganCard({required this.pelanggan, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF9B59B6).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  pelanggan.nama.isNotEmpty
                      ? pelanggan.nama[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Color(0xFF9B59B6),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pelanggan.nama,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@${pelanggan.username}',
                    style: const TextStyle(
                        color: AppColors.textHint, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  _infoRow(Icons.email_outlined, pelanggan.email),
                  if (pelanggan.noHp != null && pelanggan.noHp!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _infoRow(Icons.phone_outlined, pelanggan.noHp!),
                  ],
                  if (pelanggan.alamat != null &&
                      pelanggan.alamat!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _infoRow(Icons.location_on_outlined, pelanggan.alamat!),
                  ],
                ],
              ),
            ),
            const Icon(Icons.edit_outlined,
                color: AppColors.textHint, size: 18),
          ],
        ),
      ),
    );
  }
 
  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}