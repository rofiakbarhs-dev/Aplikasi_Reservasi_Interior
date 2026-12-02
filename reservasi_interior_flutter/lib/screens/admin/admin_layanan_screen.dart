import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/colors.dart';
import '../../models/pelayanan_model.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../utils/constants.dart';
import '../../widgets/app_widgets.dart';

class AdminLayananScreen extends StatefulWidget {
  const AdminLayananScreen({super.key});

  @override
  State<AdminLayananScreen> createState() => _AdminLayananScreenState();
}

class _AdminLayananScreenState extends State<AdminLayananScreen> {
  List<PelayananModel> _layananList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.getPelayanan();
      if (mounted && res['success'] == true) {
        setState(() {
          _layananList = (res['data'] as List)
              .map((e) => PelayananModel.fromJson(e))
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showFormDialog({PelayananModel? existing}) {
    final namaCtrl = TextEditingController(text: existing?.namaPelayanan ?? '');
    final deskCtrl = TextEditingController(text: existing?.deskripsi ?? '');
    final hargaCtrl = TextEditingController(
      text: existing?.harga?.toString() ?? '',
    );
    final durasiCtrl = TextEditingController(
      text: existing?.durasi.toString() ?? '',
    );
    String status = existing?.statusPelayanan ?? 'Aktif';
    XFile? pickedXFile;   // XFile path untuk upload (semua platform)
    Uint8List? pickedBytes; // bytes untuk preview di Flutter Web

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            existing == null ? 'Tambah Layanan' : 'Edit Layanan',
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ===== PICKER GAMBAR =====
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 80, // kompres supaya tidak terlalu besar
                    );
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      setDlg(() {
                        pickedXFile  = picked;
                        pickedBytes  = bytes;
                      });
                    }
                  },
                  child: Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.inputFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: pickedBytes != null
                          // Preview gambar yang baru dipilih (pakai bytes, support Web)
                          ? Image.memory(
                              pickedBytes!,
                              fit: BoxFit.cover,
                            )
                          : existing?.gambar != null &&
                                  existing!.gambar!.isNotEmpty
                              // Tampilkan gambar lama dari server
                              ? Image.network(
                                  '\${AppConstants.storageUrl}/\${existing.gambar}',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _placeholderWidget(),
                                )
                              // Belum ada gambar
                              : _placeholderWidget(),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  pickedBytes != null
                      ? '✓ Gambar dipilih'
                      : 'Ketuk untuk pilih gambar',
                  style: TextStyle(
                    color: pickedBytes != null
                        ? AppColors.success
                        : AppColors.textHint,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),

                AppTextField(
                  label: 'Nama Layanan',
                  hint: 'Contoh: Seat Upholstery',
                  controller: namaCtrl,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Deskripsi',
                  hint: 'Deskripsi layanan...',
                  controller: deskCtrl,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Harga',
                  hint: 'Contoh: 500000',
                  controller: hargaCtrl,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Durasi (jam)',
                  hint: 'Contoh: 3',
                  controller: durasiCtrl,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  dropdownColor: AppColors.cardLight,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Status',
                    labelStyle: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Aktif', child: Text('Aktif')),
                    DropdownMenuItem(
                        value: 'Nonaktif', child: Text('Nonaktif')),
                  ],
                  onChanged: (v) => setDlg(() => status = v ?? status),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                final data = {
                  'nama_pelayanan': namaCtrl.text.trim(),
                  'deskripsi': deskCtrl.text.trim(),
                  'harga': hargaCtrl.text.trim(),
                  'durasi': durasiCtrl.text.trim(),
                  'status_pelayanan': status,
                };
                try {
                  final res = existing == null
                      ? await ApiService.createPelayanan(
                          data,
                          gambarPath: pickedXFile?.path,
                          gambarBytes: pickedBytes,
                          gambarName: pickedXFile?.name,
                        )
                      : await ApiService.updatePelayanan(
                          existing.idPelayanan,
                          data,
                          gambarPath: pickedXFile?.path,
                          gambarBytes: pickedBytes,
                          gambarName: pickedXFile?.name,
                        );
                  if (mounted && res['success'] == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          existing == null
                              ? 'Layanan berhasil ditambahkan'
                              : 'Layanan berhasil diupdate',
                        ),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    _loadData();
                  } else {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              res['message'] ?? 'Gagal menyimpan layanan'),
                          backgroundColor: AppColors.error,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Terjadi kesalahan, coba lagi'),
                        backgroundColor: AppColors.error,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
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

  Widget _placeholderWidget() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.add_photo_alternate_outlined,
            color: AppColors.textHint, size: 36),
        SizedBox(height: 8),
        Text(
          'Pilih Gambar',
          style: TextStyle(color: AppColors.textHint, fontSize: 13),
        ),
      ],
    );
  }

  Future<void> _deleteLayanan(PelayananModel layanan) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Layanan',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          'Hapus layanan "${layanan.namaPelayanan}"?',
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
      final res = await ApiService.deletePelayanan(layanan.idPelayanan);
      if (mounted && res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Layanan berhasil dihapus'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showFormDialog(),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : _layananList.isEmpty
                      ? EmptyState(
                          title: 'Belum ada layanan',
                          subtitle: 'Tambahkan layanan pertama',
                          icon: Icons.auto_fix_high_outlined,
                          onAction: () => _showFormDialog(),
                          actionText: 'Tambah Layanan',
                        )
                      : RefreshIndicator(
                          color: AppColors.accent,
                          backgroundColor: AppColors.card,
                          onRefresh: _loadData,
                          child: ListView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(16, 12, 16, 80),
                            itemCount: _layananList.length,
                            itemBuilder: (context, i) {
                              final l = _layananList[i];
                              return _LayananCard(
                                layanan: l,
                                onEdit: () => _showFormDialog(existing: l),
                                onDelete: () => _deleteLayanan(l),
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
          const Icon(Icons.auto_fix_high_rounded, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          const Text(
            'Kelola Layanan',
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
              '${_layananList.length} layanan',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _LayananCard extends StatelessWidget {
  final PelayananModel layanan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LayananCard({
    required this.layanan,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasGambar = layanan.gambar != null && layanan.gambar!.isNotEmpty;
    final imageUrl = hasGambar
        ? '${AppConstants.storageUrl}/${layanan.gambar}'
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail gambar
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              bottomLeft: Radius.circular(14),
            ),
            child: SizedBox(
              width: 80,
              height: 80,
              child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _iconPlaceholder(),
                    )
                  : _iconPlaceholder(),
            ),
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          layanan.namaPelayanan,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      StatusBadge(
                        status: layanan.statusPelayanan ?? 'Aktif',
                        fontSize: 10,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    layanan.deskripsi,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        AppHelpers.formatRupiah(layanan.harga),
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.access_time_outlined,
                          size: 12, color: AppColors.textHint),
                      const SizedBox(width: 4),
                      Text(
                        '${layanan.durasi} jam',
                        style: const TextStyle(
                            color: AppColors.textHint, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Tombol aksi
          Column(
            children: [
              const SizedBox(height: 8),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined,
                    color: AppColors.info, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 8),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded,
                    color: AppColors.error, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 8),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _iconPlaceholder() {
    return Container(
      color: AppColors.primary.withValues(alpha: 0.15),
      child: const Center(
        child: Icon(Icons.auto_fix_high_outlined,
            color: AppColors.accent, size: 28),
      ),
    );
  }
}