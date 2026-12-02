import 'package:flutter/material.dart';
import '../../models/pelayanan_model.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import 'payment_screen.dart';

class BookingConfirmationScreen extends StatefulWidget {
  final PelayananModel pelayanan;
  final JadwalModel jadwal;

  const BookingConfirmationScreen({
    super.key,
    required this.pelayanan,
    required this.jadwal,
  });

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  final _catatanController = TextEditingController();
  // BARU: isian terpisah
  final _mobilController = TextEditingController();
  final _merkBahanController = TextEditingController();
  String? _jenisBahan;
  static const List<String> _opsiBahan = ['Kulit', 'Semi Kulit', 'Sintetis'];

  bool _isLoading = false;

  // BARU: tombol aktif kalau 3 isian wajib sudah terisi
  bool get _formValid =>
      _mobilController.text.trim().isNotEmpty &&
      _jenisBahan != null &&
      _merkBahanController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    // BARU: supaya status tombol ikut berubah saat mengetik
    _mobilController.addListener(() => setState(() {}));
    _merkBahanController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _catatanController.dispose();
    _mobilController.dispose();
    _merkBahanController.dispose();
    super.dispose();
  }

  // BARU: gabungkan semua isian jadi satu teks untuk kolom catatan
  String _gabungCatatan() {
    final baris = <String>[
      'Mobil: ${_mobilController.text.trim()}',
      'Bahan: $_jenisBahan (${_merkBahanController.text.trim()})',
    ];
    final tambahan = _catatanController.text.trim();
    if (tambahan.isNotEmpty) baris.add('Catatan: $tambahan');
    return baris.join('\n');
  }

  Future<void> _proceedToPayment() async {
    // BARU: validasi isian wajib
    if (!_formValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon isi merk mobil, jenis bahan, dan merk bahan'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = await SessionService.getUserId();

      final res = await ApiService.createPemesanan(
        idPelanggan: userId ?? '',
        idJadwal: widget.jadwal.idJadwal,
        idPelayanan: widget.pelayanan.idPelayanan,
        catatan: _gabungCatatan(), // BARU
      );

      if (!mounted) return;

      if (res['success'] == true) {
        final pemesanan = PemesananModel.fromJson(res['data']);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PaymentScreen(
              pemesanan: pemesanan,
              pelayanan: widget.pelayanan,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Gagal membuat pemesanan'),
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // BARU: judul kecil untuk tiap isian
  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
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
                  const Text(
                    'Booking Confirmation',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Service card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A2E1A),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.directions_car_rounded,
                              color: Colors.white38,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.pelayanan.namaPelayanan,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.pelayanan.deskripsi,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // BARU: Merk mobil dan tahun
                    AppTextField(
                      label: 'ISI MERK MOBIL DAN TAHUN (WAJIB)',
                      hint: 'Contoh: Toyota Avanza 2019',
                      controller: _mobilController,
                      prefixIcon: Icons.directions_car_outlined,
                    ),

                    const SizedBox(height: 16),

                    // BARU: Jenis bahan
                    _sectionLabel('JENIS BAHAN (WAJIB)'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _opsiBahan.map((b) {
                        final aktif = _jenisBahan == b;
                        return ChoiceChip(
                          label: Text(b),
                          selected: aktif,
                          onSelected: (_) => setState(() => _jenisBahan = b),
                          backgroundColor: AppColors.card,
                          selectedColor: AppColors.primary,
                          showCheckmark: false,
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

                    const SizedBox(height: 16),

                    // BARU: Merk bahan
                    AppTextField(
                      label: 'ISI MERK BAHAN (WAJIB)',
                      hint: 'Contoh: Mbtech, Leatherluxe, Forche',
                      controller: _merkBahanController,
                      prefixIcon: Icons.layers_outlined,
                    ),

                    const SizedBox(height: 16),

                    // Catatan tambahan (opsional)
                    AppTextField(
                      label: 'CATATAN TAMBAHAN (OPSIONAL)',
                      hint: 'Add any special requests or notes...',
                      controller: _catatanController,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 20),

                    // Ringkasan harga
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ringkasan Harga',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Harga Pelayanan',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                AppHelpers.formatRupiah(widget.pelayanan.harga),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(color: AppColors.border),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Bayar',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                AppHelpers.formatRupiah(widget.pelayanan.harga),
                                style: const TextStyle(
                                  color: AppColors.accent,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Detail pemesanan
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Detail Pemesanan',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _detailRow(
                            'Tanggal Pemesanan',
                            AppHelpers.formatDate(DateTime.now().toString()),
                            icon: null,
                          ),
                          const SizedBox(height: 10),
                          _detailRow(
                            'Tanggal Jadwal',
                            AppHelpers.formatDate(widget.jadwal.tanggal),
                            icon: Icons.calendar_today_outlined,
                          ),
                          const SizedBox(height: 10),
                          _detailRow(
                            'Waktu',
                            AppHelpers.formatTime(widget.jadwal.waktu),
                            icon: Icons.access_time_outlined,
                          ),
                          const SizedBox(height: 10),
                          _detailRow(
                            'Durasi',
                            widget.pelayanan.durasi,
                            icon: Icons.timelapse_outlined,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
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
                text: 'Proceed to Payment',
                // BARU: nonaktif sampai isian wajib terisi
                onPressed: _formValid ? _proceedToPayment : null,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {IconData? icon}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
