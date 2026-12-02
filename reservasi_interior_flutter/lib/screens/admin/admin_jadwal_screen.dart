import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';

class AdminJadwalScreen extends StatefulWidget {
  const AdminJadwalScreen({super.key});

  @override
  State<AdminJadwalScreen> createState() => _AdminJadwalScreenState();
}

class _AdminJadwalScreenState extends State<AdminJadwalScreen> {
  List<JadwalModel> _jadwalList = [];
  bool _isLoading = true;
  DateTime _selectedDate = DateTime.now();
  late List<DateTime> _days;

  // Cek apakah hari yang dipilih adalah Minggu (weekday == 7)
  bool get _isHariMinggu => _selectedDate.weekday == 7;

  @override
  void initState() {
    super.initState();
    // 30 hari mulai dari hari ini
    _days = List.generate(30, (i) => DateTime.now().add(Duration(days: i)));
    _loadJadwal();
  }

  Future<void> _loadJadwal() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getJadwal();
      if (mounted && res['success'] == true) {
        setState(() {
          _jadwalList = (res['data'] as List)
              .map((e) => JadwalModel.fromJson(e))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<JadwalModel> get _filteredJadwal {
    final ds =
        '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';
    return _jadwalList.where((j) => j.tanggal == ds).toList()
      ..sort((a, b) => a.waktu.compareTo(b.waktu));
  }

  // BARU: format tanggal YYYY-MM-DD
  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // BARU: bottom sheet riwayat jadwal (tanggal sebelum hari ini)
  void _bukaRiwayat() {
    final hariIni = _fmtDate(DateTime.now());
    final riwayat =
        _jadwalList.where((j) => j.tanggal.compareTo(hariIni) < 0).toList()
          ..sort((a, b) {
            final c = b.tanggal.compareTo(a.tanggal); // tanggal terbaru dulu
            return c != 0 ? c : a.waktu.compareTo(b.waktu);
          });

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  const Icon(Icons.history, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Riwayat Jadwal',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${riwayat.length} jadwal',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: riwayat.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada riwayat jadwal',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      itemCount: riwayat.length,
                      itemBuilder: (_, i) {
                        final j = riwayat[i];
                        final dipakai = j.terpakai > 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${AppHelpers.getDayName(j.tanggal)}, ${AppHelpers.formatDate(j.tanggal)}',
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Pukul ${AppHelpers.formatTime(j.waktu)} WIB',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (dipakai
                                              ? AppColors.accent
                                              : AppColors.textSecondary)
                                          .withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  dipakai ? '${j.terpakai} pesanan' : 'Kosong',
                                  style: TextStyle(
                                    color: dipakai
                                        ? AppColors.accent
                                        : AppColors.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Template jam yang sering dipakai admin (bisa kamu ubah)
  static const List<String> _templateWaktu = ['08:30', '12:30', '15:00'];

  void _showAddJadwalDialog() {
    final tanggalCtrl = TextEditingController(
      text:
          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
    );
    final waktuCtrl = TextEditingController();
    final kapasitasCtrl = TextEditingController(text: '1'); // BARU: default 1
    final Set<String> terpilih = {};

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Tambah Jadwal',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  label: 'Tanggal',
                  hint: 'YYYY-MM-DD',
                  controller: tanggalCtrl,
                  prefixIcon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 14),
                const Text(
                  'TEMPLATE WAKTU',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _templateWaktu.map((w) {
                    final aktif = terpilih.contains(w);
                    return FilterChip(
                      label: Text(w),
                      selected: aktif,
                      onSelected: (v) {
                        setDialogState(() {
                          if (v) {
                            terpilih.add(w);
                          } else {
                            terpilih.remove(w);
                          }
                        });
                      },
                      backgroundColor: AppColors.background,
                      selectedColor: AppColors.primary,
                      checkmarkColor: Colors.white,
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: aktif ? AppColors.primary : AppColors.border,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Waktu Lain (opsional)',
                  hint: 'HH:MM (contoh: 10:00)',
                  controller: waktuCtrl,
                  prefixIcon: Icons.access_time_outlined,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Kapasitas',
                  hint: 'Jumlah slot',
                  controller: kapasitasCtrl,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.people_outline_rounded,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                final tanggal = tanggalCtrl.text.trim();
                final manual = waktuCtrl.text.trim();
                final daftarWaktu = <String>{
                  ...terpilih,
                  if (manual.isNotEmpty) manual,
                }.toList()..sort();

                if (daftarWaktu.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pilih template waktu atau isi waktu dulu'),
                      backgroundColor: AppColors.error,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);
                final kapasitas =
                    int.tryParse(kapasitasCtrl.text) ?? 1; // BARU: fallback 1
                int berhasil = 0, dilewati = 0, gagal = 0;

                for (final w in daftarWaktu) {
                  // Lewati kalau jam itu sudah ada di tanggal yang sama
                  final sudahAda = _jadwalList.any(
                    (j) => j.tanggal == tanggal && j.waktu.startsWith(w),
                  );
                  if (sudahAda) {
                    dilewati++;
                    continue;
                  }
                  try {
                    final res = await ApiService.createJadwal({
                      'tanggal': tanggal,
                      'waktu': w,
                      'kapasitas': kapasitas,
                      'status_jadwal': 'Tersedia',
                    });
                    if (res['success'] == true) {
                      berhasil++;
                    } else {
                      gagal++;
                    }
                  } catch (_) {
                    gagal++;
                  }
                }

                if (!mounted) return;
                final pesan = [
                  if (berhasil > 0) '$berhasil jadwal ditambahkan',
                  if (dilewati > 0) '$dilewati sudah ada (dilewati)',
                  if (gagal > 0) '$gagal gagal disimpan',
                ].join(', ');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(pesan),
                    backgroundColor: gagal == 0
                        ? AppColors.success
                        : AppColors.error,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                if (berhasil > 0) _loadJadwal();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteJadwal(JadwalModel jadwal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Jadwal',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Hapus jadwal ${AppHelpers.formatDate(jadwal.tanggal)} pukul ${AppHelpers.formatTime(jadwal.waktu)}?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final res = await ApiService.deleteJadwal(jadwal.idJadwal);
        if (!mounted) return;

        final berhasil = res['success'] == true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res['message']?.toString() ??
                  (berhasil
                      ? 'Jadwal berhasil dihapus'
                      : 'Gagal menghapus jadwal'),
            ),
            backgroundColor: berhasil ? AppColors.success : AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );

        if (berhasil) _loadJadwal();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus jadwal: $e'),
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
      // FAB hanya muncul kalau bukan hari Minggu
      floatingActionButton: _isHariMinggu
          ? null
          : FloatingActionButton(
              onPressed: _showAddJadwalDialog,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: _buildDaySelector(),
            ),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : _isHariMinggu
                  // ===== TAMPILAN HARI MINGGU = LIBUR =====
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.beach_access_rounded,
                              size: 56,
                              color: AppColors.error,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'LIBUR',
                            style: TextStyle(
                              color: AppColors.error,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Hari Minggu tidak ada jadwal',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : _filteredJadwal.isEmpty
                  ? EmptyState(
                      title: 'Tidak ada jadwal',
                      subtitle:
                          'Belum ada jadwal untuk ${AppHelpers.formatDate('${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}')}',
                      icon: Icons.calendar_today_outlined,
                      onAction: _showAddJadwalDialog,
                      actionText: 'Tambah Jadwal',
                    )
                  : RefreshIndicator(
                      color: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadJadwal,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredJadwal.length,
                        itemBuilder: (context, i) {
                          final j = _filteredJadwal[i];
                          return _JadwalTimelineCard(
                            jadwal: j,
                            onDelete: () => _deleteJadwal(j),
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
          const Icon(
            Icons.calendar_month_rounded,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 10),
          const Text(
            'Kelola Jadwal',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            '${AppHelpers.getMonthName(_selectedDate.month)} ${_selectedDate.year}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          // BARU: tombol lihat riwayat
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white, size: 22),
            tooltip: 'Lihat riwayat',
            onPressed: _bukaRiwayat,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    return SizedBox(
      height: 68,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _days.length,
        itemBuilder: (context, i) {
          final day = _days[i];
          final isSel =
              day.day == _selectedDate.day && day.month == _selectedDate.month;
          final isMinggu = day.weekday == 7;
          return GestureDetector(
            onTap: () => setState(() => _selectedDate = day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isSel
                    ? (isMinggu ? AppColors.error : AppColors.primary)
                    : AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSel
                      ? (isMinggu ? AppColors.error : AppColors.primary)
                      : (isMinggu
                            ? AppColors.error.withValues(alpha: 0.4)
                            : AppColors.border),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppHelpers.getShortDayName(day),
                    style: TextStyle(
                      color: isSel
                          ? Colors.white
                          : (isMinggu
                                ? AppColors.error
                                : AppColors.textSecondary),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.day.toString(),
                    style: TextStyle(
                      color: isSel
                          ? Colors.white
                          : (isMinggu
                                ? AppColors.error
                                : AppColors.textPrimary),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _JadwalTimelineCard extends StatelessWidget {
  final JadwalModel jadwal;
  final VoidCallback onDelete;

  const _JadwalTimelineCard({required this.jadwal, required this.onDelete});

  Color get _statusColor =>
      jadwal.isAvailable ? AppColors.accent : AppColors.error;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              AppHelpers.formatTime(jadwal.waktu),
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Column(
          children: [
            const SizedBox(height: 18),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _statusColor,
              ),
            ),
            Container(width: 2, height: 60, color: AppColors.border),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Slot ${AppHelpers.formatTime(jadwal.waktu)}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.people_outline_rounded,
                            size: 13,
                            color: _statusColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Kapasitas: ${jadwal.kapasitas}',
                            style: TextStyle(color: _statusColor, fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            status: jadwal.statusJadwal,
                            fontSize: 10,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.error,
                    size: 18,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
