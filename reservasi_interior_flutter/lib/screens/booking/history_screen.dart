import 'package:flutter/material.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<PemesananModel> _allBookings = [];
  List<PemesananModel> _filteredBookings = [];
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

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final userId = await SessionService.getUserId();
      final res = await ApiService.getPemesananByPelanggan(userId ?? '');
      if (mounted && res['success'] == true) {
        final bookings = (res['data'] as List)
            .map((e) => PemesananModel.fromJson(e))
            .toList();
        setState(() {
          _allBookings = bookings;
          _applyFilter(_selectedFilter);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _applyFilter(String filter) {
    setState(() {
      _selectedFilter = filter;
      if (filter == 'Semua') {
        _filteredBookings = List.from(_allBookings);
      } else {
        _filteredBookings = _allBookings
            .where(
              (b) => b.statusPemesanan.toLowerCase() == filter.toLowerCase(),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  : _filteredBookings.isEmpty
                  ? EmptyState(
                      title: 'Tidak ada riwayat',
                      subtitle: _selectedFilter == 'Semua'
                          ? 'Belum ada riwayat pemesanan'
                          : 'Tidak ada pemesanan dengan status "$_selectedFilter"',
                      icon: Icons.history_outlined,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadHistory,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: _filteredBookings.length,
                        itemBuilder: (context, index) =>
                            _HistoryCard(booking: _filteredBookings[index]),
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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: const Row(
        children: [
          Icon(Icons.history_rounded, color: Colors.white, size: 24),
          SizedBox(width: 10),
          Text(
            'Riwayat Pemesanan',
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
            onTap: () => _applyFilter(filter),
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
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final PemesananModel booking;

  const _HistoryCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    return Container(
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
            style: const TextStyle(color: AppColors.textHint, fontSize: 12),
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
    );
  }
}
