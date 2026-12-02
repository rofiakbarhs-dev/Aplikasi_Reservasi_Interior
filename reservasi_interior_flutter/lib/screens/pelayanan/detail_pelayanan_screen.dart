import 'package:flutter/material.dart';
import '../../models/pelayanan_model.dart';
import '../../utils/colors.dart';
import '../../utils/helpers.dart';
import '../../core/responsive/responsive.dart';
import '../booking/pilih_jadwal_screen.dart';
import '../../utils/constants.dart';
 
class DetailPelayananScreen extends StatelessWidget {
  final PelayananModel pelayanan;
 
  const DetailPelayananScreen({super.key, required this.pelayanan});
 
  // Membangun URL gambar dengan aman:
  // - trim spasi di awal/akhir nama file (kadang muncul dari DB/admin input)
  // - encode nama file supaya spasi/karakter spesial tidak merusak URL
  String? get _imageUrl {
    final gambar = pelayanan.gambar?.trim();
    if (gambar == null || gambar.isEmpty) return null;
    return '${AppConstants.storageUrl}/${Uri.encodeComponent(gambar)}';
  }
 
  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final imageUrl = _imageUrl;
 
    return Scaffold(
      backgroundColor: AppColors.background,
 
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 1100 : double.infinity,
              ),
 
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
 
                children: [
                  // ===== IMAGE HEADER =====
                  Stack(
                    children: [
                      Container(
                        height: isDesktop ? 380 : 260,
                        width: double.infinity,
 
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(28),
                            bottomRight: Radius.circular(28),
                          ),
                        ),
 
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(28),
                            bottomRight: Radius.circular(28),
                          ),
 
                          child: imageUrl == null
                              ? Container(
                                  color: AppColors.card,
                                  child: const Center(
                                    child: Icon(
                                      Icons.directions_car_rounded,
                                      size: 80,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                )
                              : Image.network(
                                  imageUrl,
                                  fit: BoxFit.cover,
 
                                  // Tampilkan loading indicator selagi gambar dimuat
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return Container(
                                      color: AppColors.card,
                                      child: const Center(
                                        child: CircularProgressIndicator(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    );
                                  },
 
                                  errorBuilder: (context, error, stack) {
                                    // Bantu debugging: cetak error & URL yang gagal ke console
                                    debugPrint(
                                      'Gagal load gambar pelayanan: $imageUrl\nError: $error',
                                    );
                                    return Container(
                                      color: AppColors.card,
                                      child: const Center(
                                        child: Icon(
                                          Icons.directions_car_rounded,
                                          size: 80,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
 
                      Positioned(
                        top: 20,
                        left: 20,
 
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
 
                          child: Container(
                            padding: const EdgeInsets.all(10),
 
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              shape: BoxShape.circle,
                            ),
 
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
 
                  Padding(
                    padding: EdgeInsets.all(isDesktop ? 32 : 20),
 
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
 
                      children: [
                        // ===== TITLE =====
                        Text(
                          pelayanan.namaPelayanan,
 
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isDesktop ? 36 : 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
 
                        const SizedBox(height: 14),
 
                        // ===== PRICE =====
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
 
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.15),
 
                            borderRadius: BorderRadius.circular(14),
                          ),
 
                          child: Text(
                            AppHelpers.formatRupiah(pelayanan.harga),
 
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
 
                        const SizedBox(height: 28),
 
                        // ===== DESCRIPTION =====
                        const Text(
                          'Deskripsi',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
 
                        const SizedBox(height: 14),
 
                        Text(
                          pelayanan.deskripsi,
 
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 15,
                            height: 1.7,
                          ),
                        ),
 
                        const SizedBox(height: 40),
 
                        // ===== BUTTON =====
                        SizedBox(
                          width: double.infinity,
                          height: 58,
 
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PilihJadwalScreen(pelayanan: pelayanan),
                                ),
                              );
                            },
 
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
 
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
 
                            child: const Text(
                              'Booking Sekarang',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
 
                        const SizedBox(height: 30),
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
}