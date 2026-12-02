import 'package:flutter/material.dart';
import '../../models/pelayanan_model.dart';
import '../../models/booking_models.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final PemesananModel pemesanan;
  final PelayananModel pelayanan;
  final PembayaranModel pembayaran;

  const PaymentSuccessScreen({
    super.key,
    required this.pemesanan,
    required this.pelayanan,
    required this.pembayaran,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Success icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.15),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.accent,
                  size: 48,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Payment Successful!',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Your booking has been confirmed.\nWe'll send you a confirmation shortly.",
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Booking details card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Booking Details',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _detailRow('Booking ID', pemesanan.idPemesanan),
                    const SizedBox(height: 10),
                    _detailRow('Service', pelayanan.namaPelayanan),
                    const SizedBox(height: 10),
                    _detailRow(
                      'Amount Paid',
                      AppHelpers.formatRupiah(pembayaran.totalBayar),
                      valueColor: AppColors.accent,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Buttons
              // Buttons
AppButton(
  text: 'Back to Home',
  onPressed: () {
    // Mundur ke halaman paling pertama (DashboardScreen lama yang di bawah stack)
    Navigator.popUntil(context, (route) => route.isFirst);
  },
  icon: Icons.home_outlined,
),

const SizedBox(height: 12),

AppButton(
  text: 'View My Bookings',
  onPressed: () {
    // 1. Mundur dulu ke Dashboard utama agar menu bawah aman
    Navigator.popUntil(context, (route) => route.isFirst);
    
    // 2. TODO: Jalankan fungsi untuk pindah ke tab Pesanan/Booking milik pelanggan.
    // Jika di DashboardScreen kamu ada fungsi static atau callback untuk ganti indeks, panggil di sini.
  },
  isOutlined: true,
  icon: Icons.receipt_outlined,
),

const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
