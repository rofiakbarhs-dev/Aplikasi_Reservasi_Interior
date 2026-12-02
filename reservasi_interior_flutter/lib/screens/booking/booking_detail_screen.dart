import 'package:flutter/material.dart';
import '../../models/booking_models.dart';
import '../../models/pelayanan_model.dart';
import '../../services/api_service.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import 'reschedule_screen.dart';
import 'payment_screen.dart';
 
/// Halaman detail untuk SATU booking spesifik.
/// Dibuka dari "View Details" di Recent Bookings (dashboard) atau dari
/// tempat lain yang ingin menampilkan detail booking tunggal.
class BookingDetailScreen extends StatefulWidget {
  final PemesananModel booking;
 
  const BookingDetailScreen({super.key, required this.booking});
 
  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}
 
class _BookingDetailScreenState extends State<BookingDetailScreen> {
  PembayaranModel? _pembayaran;
  RescheduleModel? _reschedule;
  bool _isLoading = true;
 
  @override
  void initState() {
    super.initState();
    _loadDetail();
  }
 
  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      try {
        final pRes = await ApiService.getPembayaranByPemesanan(
          widget.booking.idPemesanan,
        );
        if (pRes['success'] == true) {
          _pembayaran = PembayaranModel.fromJson(pRes['data']);
        }
      } catch (_) {}
 
      try {
        final rRes = await ApiService.getRescheduleByPemesanan(
          widget.booking.idPemesanan,
        );
        if (rRes['success'] == true) {
          _reschedule = RescheduleModel.fromJson(rRes['data']);
        }
      } catch (_) {}
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
 
  IconData get _statusIcon {
    switch (widget.booking.statusPemesanan.toLowerCase()) {
      case 'konfirmasi':
      case 'selesai':
        return Icons.check_circle_outline_rounded;
      case 'batal':
        return Icons.cancel_outlined;
      default:
        return Icons.access_time_rounded;
    }
  }
 
  Color get _statusColor {
    switch (widget.booking.statusPemesanan.toLowerCase()) {
      case 'konfirmasi':
      case 'selesai':
        return AppColors.confirmed;
      case 'batal':
        return AppColors.error;
      default:
        return AppColors.warning;
    }
  }
 
  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final String statusBayar = _pembayaran?.statusPembayaran ?? 'Belum Lunas';
    final bool belumLunas = statusBayar.toLowerCase() == 'belum lunas';
    final statusPemesanan = booking.statusPemesanan.toLowerCase();
 
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : RefreshIndicator(
                      color: AppColors.primary,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadDetail,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ===== Nama layanan + icon status =====
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        booking.namaPelayanan ??
                                            booking.idPelayanan,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Booking #${booking.idPemesanan}',
                                        style: const TextStyle(
                                          color: AppColors.textHint,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  _statusIcon,
                                  color: _statusColor,
                                  size: 28,
                                ),
                              ],
                            ),
 
                            const SizedBox(height: 20),
 
                            // ===== Card detail info =====
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: belumLunas
                                      ? AppColors.error.withAlpha(100)
                                      : AppColors.border,
                                  width: belumLunas ? 1.2 : 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  _infoRow(
                                    Icons.calendar_today_outlined,
                                    'Booked: ${AppHelpers.formatDate(booking.tanggalPemesanan)}',
                                  ),
                                  const SizedBox(height: 8),
                                  if (booking.tanggalJadwal != null)
                                    _infoRow(
                                      Icons.access_time_outlined,
                                      'Schedule: ${AppHelpers.formatDate(booking.tanggalJadwal)} at ${AppHelpers.formatTime(booking.waktuJadwal)}',
                                    ),
                                  if (booking.catatan != null &&
                                      booking.catatan!.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    _infoRow(
                                      Icons.note_outlined,
                                      'Catatan: ${booking.catatan}',
                                    ),
                                  ],
                                  const SizedBox(height: 16),
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                                  const SizedBox(height: 16),
 
                                  _statusRow(
                                    'Status Pemesanan',
                                    booking.statusPemesanan,
                                  ),
                                  const SizedBox(height: 10),
                                  _statusRow('Status Pembayaran', statusBayar),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text(
                                        'Total Bayar',
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        AppHelpers.formatRupiah(
                                          booking.hargaPelayanan ?? 0,
                                        ),
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
 
                            // ===== Reschedule info =====
                            if (_reschedule != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withAlpha(20),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.warning.withAlpha(76),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Reschedule Request',
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        StatusBadge(
                                          status: _reschedule!.statusReschedule,
                                          fontSize: 11,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Alasan: ${_reschedule!.alasan}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      'Submitted: ${AppHelpers.formatDate(_reschedule!.tanggalPengajuan)}',
                                      style: const TextStyle(
                                        color: AppColors.textHint,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
 
                            // ===== Tombol aksi =====
                            if (statusPemesanan != 'batal' &&
                                statusPemesanan != 'selesai') ...[
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  if (belumLunas)
                                    Expanded(
                                      child: AppButton(
                                        text: 'Bayar Sekarang',
                                        onPressed: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => PaymentScreen(
                                                pemesanan: booking,
                                                pelayanan: PelayananModel(
                                                  idPelayanan:
                                                      booking.idPelayanan,
                                                  namaPelayanan:
                                                      booking.namaPelayanan ??
                                                      '',
                                                  harga:
                                                      booking
                                                          .hargaPelayanan ??
                                                      0,
                                                  deskripsi: '',
                                                  durasi: '',
                                                ),
                                              ),
                                            ),
                                          );
                                          _loadDetail();
                                        },
                                        height: 46,
                                      ),
                                    ),
                                  if (belumLunas &&
                                      (statusPemesanan == 'konfirmasi' ||
                                          statusPemesanan == 'pending'))
                                    const SizedBox(width: 10),
                                  if (statusPemesanan == 'konfirmasi' ||
                                      statusPemesanan == 'pending')
                                    Expanded(
                                      child: AppButton(
                                        text: 'Reschedule',
                                        onPressed: () async {
                                          await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  RescheduleScreen(
                                                    pemesanan: booking,
                                                  ),
                                            ),
                                          );
                                          _loadDetail();
                                        },
                                        isOutlined: true,
                                        height: 46,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ],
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
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Text(
            'Booking Detail',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _infoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
 
  Widget _statusRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        StatusBadge(status: value, fontSize: 11),
      ],
    );
  }
}