import 'package:flutter/material.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import 'booking_detail_screen.dart';

class StatusBookingScreen extends StatefulWidget {
  const StatusBookingScreen({super.key});

  @override
  State<StatusBookingScreen> createState() => _StatusBookingScreenState();
}

class _StatusBookingScreenState extends State<StatusBookingScreen> {
  List<PemesananModel> _allBookings = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';

  final List<String> _filters = [
    'Semua',
    'Pending',
    'Konfirmasi',
    'Proses',
    'Selesai',
    'Batal',
  ];

  List<PemesananModel> get _filteredBookings {
    if (_selectedFilter == 'Semua') return _allBookings;
    return _allBookings
        .where(
          (b) =>
              b.statusPemesanan.toLowerCase() == _selectedFilter.toLowerCase(),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final userId = await SessionService.getUserId();
      final res = await ApiService.getPemesananByPelanggan(userId ?? '');
      if (!mounted) return;

      if (res['success'] == true) {
        final bookings = (res['data'] as List)
            .map((e) => PemesananModel.fromJson(e))
            .toList();

        // Booking terbaru di paling atas
        bookings.sort((a, b) {
          final dateA = DateTime.tryParse(a.tanggalPemesanan ?? '');
          final dateB = DateTime.tryParse(b.tanggalPemesanan ?? '');
          if (dateA == null || dateB == null) return 0;
          return dateB.compareTo(dateA);
        });

        setState(() {
          _allBookings = bookings;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _filteredBookings;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterChips(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : bookings.isEmpty
                  ? EmptyState(
                      title: 'Belum ada pemesanan',
                      subtitle: _selectedFilter == 'Semua'
                          ? 'Mulai booking layanan pertamamu!'
                          : 'Tidak ada pemesanan dengan status "$_selectedFilter"',
                      icon: Icons.receipt_long_outlined,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: bookings.length,
                        itemBuilder: (context, index) {
                          final booking = bookings[index];
                          return _BookingCard(
                            booking: booking,
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      BookingDetailScreen(booking: booking),
                                ),
                              );
                              // Refresh setelah balik dari detail
                              _loadData();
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

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Status',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Track your bookings, payments, and reschedules',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = filter == _selectedFilter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Center(
                child: Text(
                  filter,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final PemesananModel booking;
  final VoidCallback onTap;

  const _BookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    StatusBadge(status: booking.statusPemesanan),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '#${booking.idPemesanan}',
                  style: const TextStyle(
                    color: AppColors.textHint,
                    fontSize: 12,
                  ),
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
                      AppHelpers.formatDate(booking.tanggalPemesanan),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (booking.tanggalJadwal != null) ...[
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.event_outlined,
                        size: 13,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${AppHelpers.formatDateShort(booking.tanggalJadwal)} ${AppHelpers.formatTime(booking.waktuJadwal)}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
                if (booking.hargaPelayanan != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    AppHelpers.formatRupiah(booking.hargaPelayanan),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
