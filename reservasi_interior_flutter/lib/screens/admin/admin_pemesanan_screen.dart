import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';

class AdminPemesananScreen extends StatefulWidget {
  const AdminPemesananScreen({super.key});

  @override
  State<AdminPemesananScreen> createState() => _AdminPemesananScreenState();
}

class _AdminPemesananScreenState extends State<AdminPemesananScreen> {
  List<PemesananModel> _allPemesanan = [];
  List<PemesananModel> _filtered = [];
  bool _isLoading = true;
  String _selectedFilter = 'Semua';
  final _searchController = TextEditingController();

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
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getPemesanan();
      if (mounted && res['success'] == true) {
        final list = (res['data'] as List)
            .map((e) => PemesananModel.fromJson(e))
            .toList();

        // Urutkan: pemesanan terbaru di paling atas
        list.sort((a, b) {
          final dateA = DateTime.tryParse(a.tanggalPemesanan ?? '');
          final dateB = DateTime.tryParse(b.tanggalPemesanan ?? '');
          if (dateA == null || dateB == null) return 0;
          return dateB.compareTo(dateA);
        });

        setState(() {
          _allPemesanan = list;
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
      var list = filter == 'Semua'
          ? List<PemesananModel>.from(_allPemesanan)
          : _allPemesanan
                .where(
                  (p) =>
                      p.statusPemesanan.toLowerCase() == filter.toLowerCase(),
                )
                .toList();

      final q = _searchController.text.toLowerCase();
      if (q.isNotEmpty) {
        list = list
            .where(
              (p) =>
                  (p.namaPelanggan ?? '').toLowerCase().contains(q) ||
                  (p.namaPelayanan ?? '').toLowerCase().contains(q) ||
                  p.idPemesanan.toLowerCase().contains(q),
            )
            .toList();
      }
      _filtered = list;
    });
  }

  Future<void> _updateStatus(PemesananModel p, String newStatus) async {
    try {
      final res = await ApiService.updatePemesanan(p.idPemesanan, {
        'status_pemesanan': newStatus,
      });
      if (mounted) {
        if (res['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Status diubah ke $newStatus'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          _loadData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res['message'] ?? 'Gagal update'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _konfirmasiLunas(PemesananModel p) async {
    if (p.idPembayaran == null) return;
    try {
      final res = await ApiService.updatePembayaran(p.idPembayaran!, {
        'status_pembayaran': 'Lunas',
      });
      if (mounted) {
        if (res['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pembayaran dikonfirmasi Lunas'),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
            ),
          );
          _loadData();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(res['message'] ?? 'Gagal konfirmasi'),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan sistem'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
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
            _buildSearch(),
            _buildFilterChips(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : _filtered.isEmpty
                  ? const EmptyState(
                      title: 'Tidak ada pesanan',
                      subtitle: 'Belum ada pesanan saat ini',
                      icon: Icons.receipt_long_outlined,
                    )
                  : RefreshIndicator(
                      color: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadData,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: _filtered.length,
                        itemBuilder: (context, i) => _PemesananCard(
                          pemesanan: _filtered[i],
                          onUpdateStatus: _updateStatus,
                          onKonfirmasiLunas: _konfirmasiLunas,
                        ),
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
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_rounded, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          const Text(
            'Pemesanan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${_allPemesanan.length} total',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => _applyFilter(_selectedFilter),
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Cari pesanan atau pelanggan...',
          hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textHint,
            size: 20,
          ),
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
            borderSide: const BorderSide(color: AppColors.accent),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: _filters.length,
        itemBuilder: (context, i) {
          final f = _filters[i];
          final sel = f == _selectedFilter;
          return GestureDetector(
            onTap: () => _applyFilter(f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: sel ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: sel ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Text(
                f,
                style: TextStyle(
                  color: sel ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PemesananCard extends StatelessWidget {
  final PemesananModel pemesanan;
  final Function(PemesananModel, String) onUpdateStatus;
  final Function(PemesananModel) onKonfirmasiLunas;

  const _PemesananCard({
    required this.pemesanan,
    required this.onUpdateStatus,
    required this.onKonfirmasiLunas,
  });

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textHint, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context) {
    final p = pemesanan;
    final jadwalText = p.tanggalJadwal != null
        ? '${AppHelpers.formatDateShort(p.tanggalJadwal)} • ${AppHelpers.formatTime(p.waktuJadwal)}'
        : '-';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Detail Pemesanan',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  StatusBadge(status: p.statusPemesanan, fontSize: 10),
                ],
              ),
              const SizedBox(height: 12),
              _detailRow('Kode Pesanan', p.idPemesanan),
              _detailRow('Pelanggan', p.namaPelanggan ?? p.idPelanggan),
              _detailRow('Layanan', p.namaPelayanan ?? p.idPelayanan),
              _detailRow('Jadwal', jadwalText),
              _detailRow('ID Jadwal', p.idJadwal),
              if (p.hargaPelayanan != null)
                _detailRow('Harga', AppHelpers.formatRupiah(p.hargaPelayanan)),
              _detailRow(
                'Pembayaran',
                p.statusPembayaran ?? 'Belum ada pembayaran',
              ),
              // BARU: catatan pelanggan (mobil, bahan, catatan tambahan)
              if ((p.catatan ?? '').trim().isNotEmpty)
                _detailRow('Catatan', p.catatan!.trim()),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String statusPesanan = pemesanan.statusPemesanan.toLowerCase();
    final String statusBayar = (pemesanan.statusPembayaran ?? 'belum lunas')
        .toLowerCase();

    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pemesanan.namaPelanggan ?? pemesanan.idPelanggan,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${pemesanan.idPemesanan} • ${AppHelpers.formatDateShort(pemesanan.tanggalPemesanan)}',
                        style: const TextStyle(
                          color: AppColors.textHint,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: pemesanan.statusPemesanan, fontSize: 10),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              pemesanan.namaPelayanan ?? pemesanan.idPelayanan,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            if (pemesanan.tanggalJadwal != null)
              Text(
                '${AppHelpers.formatDateShort(pemesanan.tanggalJadwal)} ${AppHelpers.formatTime(pemesanan.waktuJadwal)}',
                style: const TextStyle(color: AppColors.textHint, fontSize: 12),
              ),
            if (pemesanan.hargaPelayanan != null) ...[
              const SizedBox(height: 6),
              Text(
                AppHelpers.formatRupiah(pemesanan.hargaPelayanan),
                style: const TextStyle(
                  color: AppColors.accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],

            if (statusPesanan == 'pending') ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onUpdateStatus(pemesanan, 'Konfirmasi'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_rounded,
                              color: AppColors.accent,
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Konfirmasi',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => onUpdateStatus(pemesanan, 'Batal'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.close_rounded,
                              color: AppColors.error,
                              size: 16,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Batalkan',
                              style: TextStyle(
                                color: AppColors.error,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],

            if (statusBayar == 'lunas' && statusPesanan == 'konfirmasi') ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => onUpdateStatus(pemesanan, 'Proses'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Mulai Proses',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (statusBayar == 'belum lunas' &&
                statusPesanan != 'batal' &&
                statusPesanan != 'selesai' &&
                statusPesanan != 'proses') ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => onKonfirmasiLunas(pemesanan),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.payments_rounded,
                        color: AppColors.success,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Konfirmasi Lunas',
                        style: TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (statusPesanan == 'proses') ...[
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => onUpdateStatus(pemesanan, 'Selesai'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: AppColors.accent,
                        size: 16,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Selesaikan',
                        style: TextStyle(
                          color: AppColors.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
