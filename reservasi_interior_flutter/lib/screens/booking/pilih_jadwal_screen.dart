import 'package:flutter/material.dart';
import '../../models/pelayanan_model.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import 'booking_confirmation_screen.dart';

class PilihJadwalScreen extends StatefulWidget {
  final PelayananModel pelayanan;

  const PilihJadwalScreen({super.key, required this.pelayanan});

  @override
  State<PilihJadwalScreen> createState() => _PilihJadwalScreenState();
}

class _PilihJadwalScreenState extends State<PilihJadwalScreen> {
  List<JadwalModel> _jadwalList = [];
  bool _isLoading = true;

  DateTime _selectedDate = DateTime.now();
  JadwalModel? _selectedJadwal;

  // Days to show (7 days from today)
  late List<DateTime> _days;

  @override
  void initState() {
    super.initState();
    _days = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
    _loadJadwal();
  }

  // Layanan Fullset dikenali dari nama (sama seperti di backend)
  bool get _isFullset =>
      widget.pelayanan.namaPelayanan.toLowerCase().contains('fullset');

  Future<void> _loadJadwal() async {
    try {
      // kirim id_pelayanan supaya backend tahu ini Fullset atau bukan
      final res = await ApiService.getJadwal(
        idPelayanan: widget.pelayanan.idPelayanan,
      );
      if (mounted && res['success'] == true) {
        setState(() {
          _jadwalList = (res['data'] as List)
              .map((e) => JadwalModel.fromJson(e))
              .toList();
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String get _selectedDateStr => _fmt(_selectedDate);

  List<JadwalModel> get _filteredJadwal {
    final list = _jadwalList
        .where((j) => j.tanggal == _selectedDateStr)
        .toList();
    list.sort((a, b) => a.waktu.compareTo(b.waktu));
    return list;
  }

  // Fullset: di tanggal terpilih ada jadwal, tapi tidak ada satupun yang bisa dipilih
  bool get _fullsetPenuh =>
      _isFullset &&
      _filteredJadwal.isNotEmpty &&
      !_filteredJadwal.any((j) => j.bisaDipilih);

  // Tanggal terdekat setelah tanggal terpilih yang Fullset-nya masih bisa masuk
  String? get _tanggalFullsetBerikutnya {
    final list =
        _jadwalList
            .where(
              (j) => j.bisaDipilih && j.tanggal.compareTo(_selectedDateStr) > 0,
            )
            .map((j) => j.tanggal)
            .toList()
          ..sort();
    return list.isEmpty ? null : list.first;
  }

  // Alasan unik dari slot yang tidak bisa dipilih di tanggal terpilih
  List<String> get _alasanList {
    return _filteredJadwal
        .where((j) => !j.bisaDipilih && (j.alasan ?? '').isNotEmpty)
        .map((j) => j.alasan!)
        .toSet()
        .toList();
  }

  // BARU: info hari pengerjaan Fullset untuk tanggal terpilih
  String? get _infoFullset {
    for (final j in _filteredJadwal) {
      if ((j.info ?? '').isNotEmpty) return j.info;
    }
    return null;
  }

  void _lompatKeTanggal(String tanggal) {
    final idx = _days.indexWhere((d) => _fmt(d) == tanggal);
    if (idx != -1) {
      setState(() {
        _selectedDate = _days[idx];
        _selectedJadwal = null;
      });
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
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Month label
                          Text(
                            '${AppHelpers.getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Day selector
                          _buildDaySelector(),

                          const SizedBox(height: 24),

                          // Banner Fullset penuh
                          if (_fullsetPenuh) _buildBannerFullsetPenuh(),

                          // BARU: info hari pengerjaan Fullset (untuk layanan biasa)
                          if (!_isFullset && _infoFullset != null)
                            _buildInfoFullset(),

                          const Text(
                            'WAKTU TERSEDIA',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 12),

                          _filteredJadwal.isEmpty
                              ? Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: AppColors.card,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Center(
                                    child: Text(
                                      _selectedDate.weekday == DateTime.sunday
                                          ? 'Libur\nBengkel tutup hari Minggu'
                                          : 'Tidak ada jadwal tersedia\ndi tanggal ini',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                )
                              : _buildTimeSlots(),

                          // Alasan slot tidak bisa dipilih
                          if (_alasanList.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            ..._alasanList.map(
                              (a) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.info_outline,
                                      size: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        a,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          // Selected info
                          if (_selectedJadwal != null) _buildSelectedInfo(),
                        ],
                      ),
                    ),
            ),

            // Bottom button
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: AppButton(
                text: 'Lanjutkan',
                onPressed: _selectedJadwal != null
                    ? () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BookingConfirmationScreen(
                              pelayanan: widget.pelayanan,
                              jadwal: _selectedJadwal!,
                            ),
                          ),
                        );
                        // refresh status slot setelah kembali dari konfirmasi
                        if (mounted) {
                          setState(() {
                            _selectedJadwal = null;
                            _isLoading = true;
                          });
                          _loadJadwal();
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerFullsetPenuh() {
    final next = _tanggalFullsetBerikutnya;
    final bisaLompat = next != null && _days.any((d) => _fmt(d) == next);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.block, color: Colors.redAccent, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'FULLSET SUDAH PENUH',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  next != null
                      ? 'Fullset (pengerjaan 3 hari kerja) berikutnya tersedia mulai ${AppHelpers.getDayName(next)}, ${AppHelpers.formatDate(next)}.'
                      : 'Belum ada tanggal Fullset yang tersedia. Silakan cek lagi nanti.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                if (bisaLompat) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: () => _lompatKeTanggal(next),
                    child: const Text(
                      'Lihat tanggal tersebut →',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // BARU: kotak info hari pengerjaan Fullset
  Widget _buildInfoFullset() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orangeAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.build_circle_outlined,
            color: Colors.orangeAccent,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _infoFullset!,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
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
                'Pilih Jadwal',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Langkah 2 dari 4',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    return SizedBox(
      height: 70,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _days.length,
        itemBuilder: (context, index) {
          final day = _days[index];
          final isSelected =
              day.day == _selectedDate.day && day.month == _selectedDate.month;
          final dayName = AppHelpers.getShortDayName(day);

          return GestureDetector(
            onTap: () => setState(() {
              _selectedDate = day;
              _selectedJadwal = null;
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 54,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayName,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    day.day.toString(),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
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

  Widget _buildTimeSlots() {
    final slots = _filteredJadwal;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.6,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final jadwal = slots[index];
        final isSelected = _selectedJadwal?.idJadwal == jadwal.idJadwal;
        final isFull = !jadwal.bisaDipilih;

        return GestureDetector(
          onTap: isFull ? null : () => setState(() => _selectedJadwal = jadwal),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isFull
                  ? AppColors.card.withValues(alpha: 0.5)
                  : isSelected
                  ? AppColors.primary
                  : AppColors.card,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isFull
                    ? AppColors.border.withValues(alpha: 0.5)
                    : isSelected
                    ? AppColors.primary
                    : AppColors.border,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppHelpers.formatTime(jadwal.waktu),
                    style: TextStyle(
                      color: isFull
                          ? AppColors.textHint
                          : isSelected
                          ? Colors.white
                          : AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: isFull ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (isFull) ...[
                    const SizedBox(height: 2),
                    const Text(
                      'Penuh',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectedInfo() {
    final jadwal = _selectedJadwal!;
    final dayName = AppHelpers.getDayName(jadwal.tanggal);
    final dateFormatted = AppHelpers.formatDate(jadwal.tanggal);
    final time = AppHelpers.formatTime(jadwal.waktu);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              color: AppColors.accent,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$dayName, $dateFormatted — $time WIB',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
