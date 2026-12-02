import 'package:flutter/material.dart';
import '../../models/pelayanan_model.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import '../pelayanan/pelayanan_screen.dart';
import '../pelayanan/detail_pelayanan_screen.dart';
import '../booking/booking_detail_screen.dart';
import '../../core/responsive/responsive.dart';
import '../../utils/constants.dart';
 
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
 
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}
 
class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  String _userName = '';
  String _userId = '';
 
  List<PelayananModel> _pelayananList = [];
  List<PemesananModel> _recentBookings = [];
  bool _isLoading = true;
 
  final List<Map<String, dynamic>> _serviceIcons = [
    {'icon': Icons.chair_outlined, 'color': Color(0xFFE07B39)},
    {'icon': Icons.grid_4x4_outlined, 'color': Color(0xFF4895EF)},
    {'icon': Icons.roofing_outlined, 'color': Color(0xFF7B2D8B)},
    {'icon': Icons.auto_fix_high_outlined, 'color': Color(0xFFF4A261)},
  ];
 
  @override
  void initState() {
    super.initState();
    _loadData();
  }
 
  Future<void> _loadData() async {
    _userName = (await SessionService.getUserName()) ?? 'Pengguna';
    _userId = (await SessionService.getUserId()) ?? '';
 
    try {
      final pelayananRes = await ApiService.getPelayanan();
      final bookingRes = await ApiService.getPemesananByPelanggan(_userId);
 
      if (mounted) {
        setState(() {
          if (pelayananRes['success'] == true) {
            _pelayananList = (pelayananRes['data'] as List)
                .map((e) => PelayananModel.fromJson(e))
                .toList();
          }
          if (bookingRes['success'] == true) {
            final allBookings = (bookingRes['data'] as List)
                .map((e) => PemesananModel.fromJson(e))
                .toList();
 
            // Urutkan dulu: booking terbaru paling atas, baru ambil 3 teratas
            allBookings.sort((a, b) {
              final dateA = DateTime.tryParse(a.tanggalPemesanan ?? '');
              final dateB = DateTime.tryParse(b.tanggalPemesanan ?? '');
              if (dateA == null || dateB == null) return 0;
              return dateB.compareTo(dateA); // descending: terbaru duluan
            });
 
            _recentBookings = allBookings.take(3).toList();
          }
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildHomeTab(),
    );
  }
 
  Widget _buildHomeTab() {
    final isDesktop = Responsive.isDesktop(context);
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.card,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 1200 : double.infinity,
              ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                    isDesktop ? 32 : 20,
                    24,
                    isDesktop ? 32 : 20,
                    0,),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildServicesSection(),
                    const SizedBox(height: 28),
                    _buildBookButton(),
                    const SizedBox(height: 28),
                    _buildRecentBookings(),
                    const SizedBox(height: 24),
                  ],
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
 
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hello, Welcome Back',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
 
  Widget _buildServicesSection() {
    final isDesktop = Responsive.isDesktop(context);
    return Column(
      children: [
        SectionHeader(
          title: 'Our Services',
          actionText: 'See All',
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PelayananScreen()),
          ),
        ),
        const SizedBox(height: 16),
        _isLoading
            ? const SizedBox(height: 160, child: AppLoading())
            : _pelayananList.isEmpty
            ? const EmptyState(
                title: 'Belum ada layanan',
                subtitle: 'Layanan akan segera hadir',
                icon: Icons.auto_fix_high_outlined,
              )
            : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 4 : 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.3,
                ),
                itemCount: _pelayananList.length > 4
                    ? 4
                    : _pelayananList.length,
                itemBuilder: (context, index) {
                  final pelayanan = _pelayananList[index];
                  final iconData = _serviceIcons[index % _serviceIcons.length];
                  return _ServiceCard(
                    pelayanan: pelayanan,
                    iconData: iconData['icon'] as IconData,
                    iconColor: iconData['color'] as Color,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DetailPelayananScreen(pelayanan: pelayanan),
                      ),
                    ),
                  );
                },
              ),
      ],
    );
  }
 
  Widget _buildBookButton() {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PelayananScreen()),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              color: AppColors.accent,
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'Book a Service',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildRecentBookings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Recent Bookings'),
        const SizedBox(height: 16),
        if (_isLoading)
          const SizedBox(height: 100, child: AppLoading())
        else if (_recentBookings.isEmpty)
          const EmptyState(
            title: 'Belum ada pemesanan',
            subtitle: 'Mulai booking layanan pertamamu!',
            icon: Icons.receipt_long_outlined,
          )
        else
          ..._recentBookings.map(
            (booking) => _RecentBookingCard(
              booking: booking,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookingDetailScreen(booking: booking),
                  ),
                );
                // Refresh data dashboard setelah balik dari detail
                // (kalau-kalau status/pembayaran berubah di sana)
                _loadData();
              },
            ),
          ),
      ],
    );
  }
 
  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textHint,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_outlined),
            activeIcon: Icon(Icons.receipt_rounded),
            label: 'Status',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history_rounded),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
 
// ===== SERVICE CARD WIDGET =====
class _ServiceCard extends StatelessWidget {
  final PelayananModel pelayanan;
  final IconData iconData;
  final Color iconColor;
  final VoidCallback onTap;
 
  const _ServiceCard({
    required this.pelayanan,
    required this.iconData,
    required this.iconColor,
    required this.onTap,
  });
 
  // Sama persis dengan logika di DetailPelayananScreen, biar konsisten
  String? get _imageUrl {
    final gambar = pelayanan.gambar?.trim();
    if (gambar == null || gambar.isEmpty) return null;
    return '${AppConstants.storageUrl}/${Uri.encodeComponent(gambar)}';
  }
 
  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageUrl;
 
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== AREA GAMBAR =====
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: imageUrl != null
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: AppColors.surface,
                            child: const Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          // Bantu debugging: cetak error & URL yang gagal ke console
                          debugPrint(
                            'Gagal load gambar pelayanan (dashboard): $imageUrl\nError: $error',
                          );
                          // Kalau gambar gagal dimuat, fallback ke icon
                          return Container(
                            color: iconColor.withValues(alpha: 0.15),
                            child: Center(
                              child:
                                  Icon(iconData, color: iconColor, size: 28),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: iconColor.withValues(alpha: 0.15),
                        child: Center(
                          child: Icon(iconData, color: iconColor, size: 28),
                        ),
                      ),
              ),
            ),
            // ===== NAMA LAYANAN =====
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                pelayanan.namaPelayanan,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
 
// ===== RECENT BOOKING CARD =====
class _RecentBookingCard extends StatelessWidget {
  final PemesananModel booking;
  final VoidCallback onTap;
 
  const _RecentBookingCard({required this.booking, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    booking.namaPelayanan ?? booking.idPelayanan,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                StatusBadge(status: booking.statusPemesanan),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  AppHelpers.formatDate(
                    booking.tanggalJadwal ?? booking.tanggalPemesanan,
                  ),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                if (booking.waktuJadwal != null) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.access_time_outlined,
                    size: 13,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    AppHelpers.formatTime(booking.waktuJadwal),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'View Details →',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (booking.hargaPelayanan != null)
                  Text(
                    AppHelpers.formatRupiah(booking.hargaPelayanan),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}