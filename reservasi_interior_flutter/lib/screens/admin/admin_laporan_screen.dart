import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
 
class AdminLaporanScreen extends StatefulWidget {
  const AdminLaporanScreen({super.key});
 
  @override
  State<AdminLaporanScreen> createState() => _AdminLaporanScreenState();
}
 
class _AdminLaporanScreenState extends State<AdminLaporanScreen> {
  List<PembayaranModel> _pembayaranList = [];
  List<RescheduleModel> _rescheduleList = [];
  List<PemesananModel> _pemesananList = [];
  bool _isLoading = true;
  String _selectedTab = 'Pesanan';
 
  final List<String> _tabs = ['Pesanan', 'Pembayaran', 'Reschedule'];
 
  @override
  void initState() {
    super.initState();
    _loadData();
  }
 
  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final pemRes = await ApiService.getPemesanan();
      final payRes = await ApiService.getAllPembayaran();
      final reRes = await ApiService.getReschedule();
 
      if (mounted) {
        setState(() {
          if (pemRes['success'] == true) {
            _pemesananList = (pemRes['data'] as List)
                .map((e) => PemesananModel.fromJson(e))
                .toList()
              ..sort((a, b) {
                final dA = DateTime.tryParse(a.tanggalPemesanan ?? '');
                final dB = DateTime.tryParse(b.tanggalPemesanan ?? '');
                if (dA == null || dB == null) return 0;
                return dB.compareTo(dA);
              });
          }
          if (payRes['success'] == true) {
            _pembayaranList = (payRes['data'] as List)
                .map((e) => PembayaranModel.fromJson(e))
                .toList()
              ..sort((a, b) {
                final dA = DateTime.tryParse(a.tanggalPembayaran ?? '');
                final dB = DateTime.tryParse(b.tanggalPembayaran ?? '');
                if (dA == null || dB == null) return 0;
                return dB.compareTo(dA);
              });
          }
          if (reRes['success'] == true) {
            _rescheduleList = (reRes['data'] as List)
                .map((e) => RescheduleModel.fromJson(e))
                .toList()
              ..sort((a, b) {
                final dA = DateTime.tryParse(a.tanggalPengajuan ?? '');
                final dB = DateTime.tryParse(b.tanggalPengajuan ?? '');
                if (dA == null || dB == null) return 0;
                return dB.compareTo(dA);
              });
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }
 
  int get _totalPembayaran => _pembayaranList.length;
  int get _lunas => _pembayaranList.where((p) => p.statusPembayaran.toLowerCase() == 'lunas').length;
  int get _dibatalkan => _pemesananList.where((p) => p.statusPemesanan.toLowerCase() == 'batal').length;
  double get _totalRevenue => _pembayaranList.fold(0, (s, p) => s + (double.tryParse(p.totalBayar.toString()) ?? 0));
 
  Future<void> _exportToPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            pw.Header(
              level: 0,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('LAPORAN ADMINISTRASI CAR INTERIOR', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Total Omset: ${AppHelpers.formatRupiah(_totalRevenue)}', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Text('Dicetak pada tanggal: 19 Mei 2026', style: const pw.TextStyle(fontSize: 9)),
            pw.SizedBox(height: 20),
            pw.Text('1. Riwayat Pesanan', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['ID Pesanan', 'Pelanggan', 'Layanan', 'Tanggal', 'Status'],
              data: _pemesananList.map((p) => [p.idPemesanan, p.namaPelanggan ?? '-', p.namaPelayanan ?? '-', AppHelpers.formatDateShort(p.tanggalPemesanan), p.statusPemesanan]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF1E3A8A)),
              cellHeight: 22,
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {0: pw.Alignment.centerLeft, 1: pw.Alignment.centerLeft, 2: pw.Alignment.centerLeft, 3: pw.Alignment.center, 4: pw.Alignment.center},
            ),
            pw.SizedBox(height: 25),
            pw.Text('2. Data Realisasi Pembayaran', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: ['ID Bayar', 'Pelanggan', 'Metode', 'Tanggal', 'Status', 'Nominal'],
              data: _pembayaranList.map((p) => [p.idPembayaran, p.namaPelanggan ?? '-', p.metodePembayaran ?? 'Transfer', AppHelpers.formatDateShort(p.tanggalPembayaran), p.statusPembayaran, AppHelpers.formatRupiah(p.totalBayar)]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF16A34A)),
              cellHeight: 22,
              cellStyle: const pw.TextStyle(fontSize: 9),
              cellAlignments: {0: pw.Alignment.centerLeft, 1: pw.Alignment.centerLeft, 2: pw.Alignment.center, 3: pw.Alignment.center, 4: pw.Alignment.center, 5: pw.Alignment.centerRight},
            ),
          ];
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save(), name: 'Laporan_Car_Interior.pdf');
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSummaryCards(),
            _buildTabBar(),
            Expanded(
              child: _isLoading
                  ? const AppLoading()
                  : RefreshIndicator(
                      color: AppColors.accent,
                      backgroundColor: AppColors.card,
                      onRefresh: _loadData,
                      child: _buildContent(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
 
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.primaryDark, AppColors.primary]),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(20), bottomRight: Radius.circular(20)),
      ),
      child: Row(
        children: [
          GestureDetector(onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white, size: 20)),
          const SizedBox(width: 12),
          const Text('Laporan', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const Spacer(),
          GestureDetector(
            onTap: _exportToPDF,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.white.withAlpha(51), borderRadius: BorderRadius.circular(8)),
              child: const Row(children: [Icon(Icons.download_outlined, color: Colors.white, size: 16), SizedBox(width: 4), Text('Export PDF', style: TextStyle(color: Colors.white, fontSize: 12))]),
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _buildSummaryCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        children: [
          Expanded(child: _SummaryCard(value: _totalPembayaran.toString(), label: 'Total', color: AppColors.info)),
          const SizedBox(width: 10),
          Expanded(child: _SummaryCard(value: _lunas.toString(), label: 'Selesai', color: AppColors.accent)),
          const SizedBox(width: 10),
          Expanded(child: _SummaryCard(value: _dibatalkan.toString(), label: 'Dibatal', color: AppColors.error)),
        ],
      ),
    );
  }
 
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: Row(
        children: _tabs.map((tab) {
          final sel = tab == _selectedTab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = tab),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(color: sel ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(8)),
                child: Text(tab, textAlign: TextAlign.center, style: TextStyle(color: sel ? Colors.white : AppColors.textSecondary, fontSize: 13, fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
 
  Widget _buildContent() {
    switch (_selectedTab) {
      case 'Pembayaran': return _buildPembayaranTable();
      case 'Reschedule': return _buildRescheduleTable();
      default: return _buildPesananTable();
    }
  }
 
  Widget _buildPesananTable() {
    return _pemesananList.isEmpty
        ? const EmptyState(title: 'Belum ada pesanan', subtitle: '', icon: Icons.receipt_outlined)
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _pemesananList.length,
            itemBuilder: (context, i) {
              final p = _pemesananList[i];
              return _LaporanRow(id: p.idPemesanan, pelanggan: p.namaPelanggan ?? p.idPelanggan, layanan: p.namaPelayanan ?? p.idPelayanan, tanggal: AppHelpers.formatDateShort(p.tanggalPemesanan), status: p.statusPemesanan, nominal: p.hargaPelayanan != null ? AppHelpers.formatRupiah(p.hargaPelayanan) : '-');
            },
          );
  }
 
  Widget _buildPembayaranTable() {
    return _pembayaranList.isEmpty
        ? const EmptyState(title: 'Belum ada pembayaran', subtitle: '', icon: Icons.payment_outlined)
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _pembayaranList.length,
            itemBuilder: (context, i) {
              final p = _pembayaranList[i];
              return _LaporanRow(id: p.idPembayaran, pelanggan: p.namaPelanggan ?? p.idPembayaran, layanan: p.metodePembayaran ?? '-', tanggal: AppHelpers.formatDateShort(p.tanggalPembayaran), status: p.statusPembayaran, nominal: AppHelpers.formatRupiah(p.totalBayar));
            },
          );
  }
 
  Widget _buildRescheduleTable() {
    return _rescheduleList.isEmpty
        ? const EmptyState(title: 'Belum ada reschedule', subtitle: '', icon: Icons.event_repeat_outlined)
        : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: _rescheduleList.length,
            itemBuilder: (context, i) {
              final r = _rescheduleList[i];
              return _LaporanRow(id: r.idReschedule, pelanggan: r.namaPelanggan ?? r.idPemesanan, layanan: r.alasan, tanggal: AppHelpers.formatDateShort(r.tanggalPengajuan), status: r.statusReschedule, nominal: '');
            },
          );
  }
}
 
class _SummaryCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
 
  const _SummaryCard({required this.value, required this.label, required this.color});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: color.withAlpha(25), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withAlpha(76))),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}
 
class _LaporanRow extends StatelessWidget {
  final String id;
  final String pelanggan;
  final String layanan;
  final String tanggal;
  final String status;
  final String nominal;
 
  const _LaporanRow({required this.id, required this.pelanggan, required this.layanan, required this.tanggal, required this.status, required this.nominal});
 
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(id, style: const TextStyle(color: AppColors.textHint, fontSize: 10)),
                Text(pelanggan, style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
                Text(layanan, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(tanggal, style: const TextStyle(color: AppColors.textHint, fontSize: 11)),
                const SizedBox(height: 4),
                StatusBadge(status: status, fontSize: 9),
                const SizedBox(height: 4),
                Text(nominal, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
 