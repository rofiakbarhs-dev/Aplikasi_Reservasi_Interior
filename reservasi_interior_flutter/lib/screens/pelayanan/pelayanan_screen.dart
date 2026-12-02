import 'package:flutter/material.dart';
import '../../models/pelayanan_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import 'detail_pelayanan_screen.dart';

class PelayananScreen extends StatefulWidget {
  const PelayananScreen({super.key});

  @override
  State<PelayananScreen> createState() => _PelayananScreenState();
}

class _PelayananScreenState extends State<PelayananScreen> {
  List<PelayananModel> _pelayananList = [];
  bool _isLoading = true;

  // Gambar placeholder per layanan (simulasi gambar interior mobil)
  final List<Color> _cardColors = [
    const Color(0xFF1A2E1A),
    const Color(0xFF1A1A2E),
    const Color(0xFF2E1A1A),
    const Color(0xFF1E2A1E),
    const Color(0xFF2A1E2A),
    const Color(0xFF2E2A1A),
  ];

  final List<IconData> _serviceIcons = [
    Icons.chair_outlined,
    Icons.grid_4x4_outlined,
    Icons.roofing_outlined,
    Icons.dashboard_outlined,
    Icons.door_back_door_outlined,
    Icons.auto_fix_high_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _loadPelayanan();
  }

  Future<void> _loadPelayanan() async {
    try {
      final res = await ApiService.getPelayanan();
      if (mounted && res['success'] == true) {
        setState(() {
          _pelayananList = (res['data'] as List)
              .map((e) => PelayananModel.fromJson(e))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : _pelayananList.isEmpty
                  ? EmptyState(
                      title: 'Belum ada layanan',
                      subtitle: 'Layanan akan segera tersedia',
                      icon: Icons.auto_fix_high_outlined,
                      onAction: _loadPelayanan,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadPelayanan,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                        itemCount: _pelayananList.length,
                        itemBuilder: (context, index) {
                          return _PelayananCard(
                            pelayanan: _pelayananList[index],
                            bgColor: _cardColors[index % _cardColors.length],
                            icon: _serviceIcons[index % _serviceIcons.length],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPelayananScreen(
                                  pelayanan: _pelayananList[index],
                                ),
                              ),
                            ),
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

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios_rounded,
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Our Services',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Choose from our professional car interior services',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PelayananCard extends StatelessWidget {
  final PelayananModel pelayanan;
  final Color bgColor;
  final IconData icon;
  final VoidCallback onTap;

  const _PelayananCard({
    required this.pelayanan,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  // Sama dengan logika gambar di DashboardScreen
  Widget _buildImage() {
    // Tampil kalau gambar kosong atau gagal dimuat
    final fallback = Container(
      color: bgColor,
      child: Center(
        child: Icon(icon, size: 64, color: Colors.white.withValues(alpha: 0.2)),
      ),
    );

    final gambar = pelayanan.gambar?.trim();
    if (gambar == null || gambar.isEmpty) return fallback;

    final url = '${AppConstants.storageUrl}/${Uri.encodeComponent(gambar)}';
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Gagal load gambar pelayanan: $url\nError: $error');
        return fallback;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildImage(),
                    // Status badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: StatusBadge(
                        status: pelayanan.statusPelayanan ?? 'Tersedia',
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          pelayanan.namaPelayanan,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: onTap,
                        child: const Text(
                          'View Details',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pelayanan.deskripsi,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        pelayanan.durasi,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        AppHelpers.formatRupiah(pelayanan.harga),
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
