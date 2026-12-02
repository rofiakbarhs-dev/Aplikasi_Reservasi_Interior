import 'package:flutter/material.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';

class RescheduleScreen extends StatefulWidget {
  final PemesananModel pemesanan;

  const RescheduleScreen({super.key, required this.pemesanan});

  @override
  State<RescheduleScreen> createState() => _RescheduleScreenState();
}

class _RescheduleScreenState extends State<RescheduleScreen> {
  List<JadwalModel> _jadwalList = [];
  JadwalModel? _selectedJadwal;
  final _alasanController = TextEditingController();
  bool _isLoading = true;
  bool _isSubmitting = false;

  DateTime _selectedDate = DateTime.now();

  // Days to show (7 days from today) - sama seperti layar booking
  late List<DateTime> _days;

  @override
  void initState() {
    super.initState();
    _days = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
    _loadJadwal();
  }

  @override
  void dispose() {
    _alasanController.dispose();
    super.dispose();
  }

  Future<void> _loadJadwal() async {
    try {
      final res = await ApiService.getJadwal();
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

  // Alasan unik dari slot yang tidak bisa dipilih di tanggal terpilih
  List<String> get _alasanList {
    return _filteredJadwal
        .where((j) => !j.bisaDipilih && (j.alasan ?? '').isNotEmpty)
        .map((j) => j.alasan!)
        .toSet()
        .toList();
  }

  // Info hari pengerjaan Fullset untuk tanggal terpilih
  String? get _infoFullset {
    for (final j in _filteredJadwal) {
      if ((j.info ?? '').isNotEmpty) return j.info;
    }
    return null;
  }

  Future<void> _submitReschedule() async {
    if (_selectedJadwal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih jadwal baru terlebih dahulu'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (_alasanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alasan reschedule wajib diisi'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final today =
          '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}';

      final res = await ApiService.createReschedule(
        idPemesanan: widget.pemesanan.idPemesanan,
        idJadwalBaru: _selectedJadwal!.idJadwal,
        alasan: _alasanController.text.trim(),
        tanggalPengajuan: today,
      );

      if (!mounted) return;

      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permintaan reschedule berhasil dikirim!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Gagal kirim reschedule'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak bisa terhubung ke server'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
                          // Current booking info
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Current Booking',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Booking ID: #${widget.pemesanan.idPemesanan}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (widget.pemesanan.tanggalJadwal != null)
                                  Text(
                                    'Current Date: ${AppHelpers.formatDate(widget.pemesanan.tanggalJadwal)} at ${AppHelpers.formatTime(widget.pemesanan.waktuJadwal)}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          const Text(
                            'Select New Schedule',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),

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

                          // Info hari pengerjaan Fullset
                          if (_infoFullset != null) _buildInfoFullset(),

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
                                      style: const TextStyle(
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
                          const SizedBox(height: 24),

                          AppTextField(
                            label: 'Alasan Reschedule',
                            hint: 'Please provide your reason for rescheduling',
                            controller: _alasanController,
                            maxLines: 3,
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Tanggal Pengajuan',
                            hint: '',
                            readOnly: true,
                            controller: TextEditingController(
                              text: AppHelpers.formatDate(
                                DateTime.now().toString(),
                              ),
                            ),
                            prefixIcon: Icons.calendar_today_outlined,
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: AppButton(
                text: 'Submit Reschedule Request',
                onPressed: _submitReschedule,
                isLoading: _isSubmitting,
              ),
            ),
          ],
        ),
      ),
    );
  }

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

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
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
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reschedule Booking',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Choose new schedule and provide reason',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
