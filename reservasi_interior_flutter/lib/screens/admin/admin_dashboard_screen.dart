import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../models/booking_models.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/app_widgets.dart';
import '../auth/login_screen.dart';
import 'admin_pemesanan_screen.dart';
import 'admin_jadwal_screen.dart';
import 'admin_layanan_screen.dart';
import 'admin_reschedule_screen.dart';
import 'admin_laporan_screen.dart';
import 'admin_pelanggan_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _currentIndex = 0;
  String _adminName = '';

  @override
  void initState() {
    super.initState();
    _loadAdmin();
  }

  Future<void> _loadAdmin() async {
    _adminName = (await SessionService.getUserName()) ?? 'Admin';
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _AdminHomeTab(
            onLihatSemua: () {
              setState(() {
                _currentIndex = 1; // Tab Pesanan
              });
            },
          ),
          const AdminPemesananScreen(),
          const AdminJadwalScreen(),
          const AdminLayananScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.accent,
          unselectedItemColor: AppColors.textHint,
          selectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_outlined),
              activeIcon: Icon(Icons.receipt_rounded),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month_rounded),
              label: 'Jadwal',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_fix_high_outlined),
              activeIcon: Icon(Icons.auto_fix_high_rounded),
              label: 'Layanan',
            ),
          ],
        ),
      ),
    );
  }
}

// ===== ADMIN HOME TAB =====
const List<String> _hariPendek = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];
const List<String> _hariPanjang = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class _AdminHomeTab extends StatefulWidget {
  final VoidCallback onLihatSemua;
  const _AdminHomeTab({required this.onLihatSemua});

  @override
  State<_AdminHomeTab> createState() => _AdminHomeTabState();
}

class _AdminHomeTabState extends State<_AdminHomeTab> {
  List<PemesananModel> _allPemesanan = [];
  List<PembayaranModel> _allPembayaran = [];
  bool _isLoading = true;
  String _adminName = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    _adminName = (await SessionService.getUserName()) ?? 'Admin';
    try {
      final pemRes = await ApiService.getPemesanan();
      final payRes = await ApiService.getAllPembayaran();
      if (mounted) {
        setState(() {
          if (pemRes['success'] == true) {
            _allPemesanan = (pemRes['data'] as List)
                .map((e) => PemesananModel.fromJson(e))
                .toList();
          }
          if (payRes['success'] == true) {
            _allPembayaran = (payRes['data'] as List)
                .map((e) => PembayaranModel.fromJson(e))
                .toList();
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------- DATA ----------

  int get _todayPesanan {
    final today = DateTime.now();
    return _allPemesanan.where((p) {
      final d = DateTime.tryParse(p.tanggalPemesanan);
      return d != null && _sameDay(d, today);
    }).length;
  }

  int _count(String status) => _allPemesanan
      .where((p) => p.statusPemesanan.toLowerCase() == status)
      .length;

  /// Pendapatan bulan ini: hanya pembayaran berstatus Lunas.
  double get _pendapatanBulanIni {
    final now = DateTime.now();
    return _allPembayaran
        .where((p) => p.statusPembayaran.toLowerCase() == 'lunas')
        .fold<double>(0, (sum, p) {
          final d = DateTime.tryParse(p.tanggalPembayaran);
          if (d == null || d.year != now.year || d.month != now.month)
            return sum;
          return sum + (double.tryParse(p.totalBayar.toString()) ?? 0);
        });
  }

  List<DateTime> get _tujuhHari {
    final now = DateTime.now();
    return List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - (6 - i)),
    );
  }

  List<double> get _pesananPerHari => _tujuhHari
      .map(
        (day) => _allPemesanan
            .where((p) {
              final d = DateTime.tryParse(p.tanggalPemesanan);
              return d != null && _sameDay(d, day);
            })
            .length
            .toDouble(),
      )
      .toList();

  List<PemesananModel> get _terbaru {
    final list = List<PemesananModel>.from(_allPemesanan);
    list.sort((a, b) {
      final da = DateTime.tryParse(a.tanggalPemesanan);
      final db = DateTime.tryParse(b.tanggalPemesanan);
      if (da == null || db == null) return 0;
      return db.compareTo(da);
    });
    return list.take(5).toList();
  }

  Future<void> _logout() async {
    await SessionService.clearSession();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ---------- BUILD ----------

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.accent,
        backgroundColor: AppColors.card,
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _isLoading
                        ? const SizedBox(height: 200, child: AppLoading())
                        : LayoutBuilder(
                            builder: (context, c) => _buildBody(c.maxWidth),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(double w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatCards(w),
        const SizedBox(height: 20),
        _buildChart(),
        const SizedBox(height: 24),
        _buildTerbaru(),
        const SizedBox(height: 24),
        _buildQuickActions(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings_outlined,
                      color: Colors.white70,
                      size: 16,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Admin Panel',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _adminName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _logout,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 4 KARTU ANGKA ----------

  Widget _buildStatCards(double w) {
    const gap = 12.0;
    final cols = w >= 700 ? 4 : 2;
    final cardW = (w - gap * (cols - 1)) / cols;
    final pending = _count('pending');

    final cards = <Widget>[
      _StatCard(
        title: 'Pesanan Hari Ini',
        value: _todayPesanan.toString(),
        note: 'Masuk hari ini',
        icon: Icons.receipt_rounded,
        color: AppColors.info,
      ),
      _StatCard(
        title: 'Pendapatan Bulan Ini',
        value: AppHelpers.formatRupiah(_pendapatanBulanIni),
        note: 'Pembayaran lunas',
        icon: Icons.attach_money_rounded,
        color: AppColors.accent,
      ),
      _StatCard(
        title: 'Total Pesanan',
        value: _allPemesanan.length.toString(),
        note: '${_count('selesai')} sudah selesai',
        icon: Icons.people_outlined,
        color: const Color(0xFF9B59B6),
      ),
      _StatCard(
        title: 'Pending',
        value: pending.toString(),
        note: pending == 0 ? 'Semua sudah ditangani' : 'Perlu dikonfirmasi',
        icon: Icons.hourglass_empty_rounded,
        color: AppColors.warning,
        onTap: widget.onLihatSemua,
      ),
    ];

    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: cards.map((c) => SizedBox(width: cardW, child: c)).toList(),
    );
  }

  // ---------- 1 GRAFIK ----------

  Widget _buildChart() {
    final values = _pesananPerHari;
    final days = _tujuhHari;
    final total = values.fold<double>(0, (a, b) => a + b).round();

    var maxI = 0;
    for (int i = 1; i < values.length; i++) {
      if (values[i] > values[maxI]) maxI = i;
    }
    final note = total == 0
        ? 'Belum ada pesanan dalam 7 hari terakhir.'
        : 'Total $total pesanan. Tersibuk hari ${_hariPanjang[days[maxI].weekday - 1]} (${values[maxI].round()}).';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pesanan 7 Hari Terakhir',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          _BarChart(
            values: values,
            labels: days.map((d) => _hariPendek[d.weekday - 1]).toList(),
          ),
          const SizedBox(height: 12),
          Text(
            note,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- PESANAN TERBARU ----------

  Widget _buildTerbaru() {
    final list = _terbaru;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Pesanan Terbaru',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            GestureDetector(
              onTap: widget.onLihatSemua,
              child: const Text(
                'Lihat Semua',
                style: TextStyle(color: AppColors.accent, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          const Text(
            'Belum ada pesanan.',
            style: TextStyle(color: AppColors.textHint, fontSize: 13),
          )
        else
          ...list.map((p) => _RecentPesananCard(pemesanan: p)),
      ],
    );
  }

  // ---------- MENU ADMIN ----------

  Widget _buildQuickActions() {
    final actions = <_QuickActionData>[
      _QuickActionData(
        icon: Icons.event_repeat_rounded,
        label: 'Reschedule',
        color: AppColors.warning,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminRescheduleScreen()),
        ),
      ),
      _QuickActionData(
        icon: Icons.bar_chart_rounded,
        label: 'Laporan',
        color: AppColors.info,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminLaporanScreen()),
        ),
      ),
      _QuickActionData(
        icon: Icons.people_outline_rounded,
        label: 'Pelanggan',
        color: const Color(0xFF9B59B6),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminPelangganScreen()),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Menu Admin',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        // Tiga tombol selalu melebar penuh dan sama lebar.
        LayoutBuilder(
          builder: (context, c) {
            final vertical =
                c.maxWidth < 480; // HP: ikon di atas, teks di bawah
            return Row(
              children: [
                for (int i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(data: actions[i], vertical: vertical),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

// ===== WIDGET PENDUKUNG =====

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String note;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.note,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                note,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.textHint, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Grafik batang sederhana tanpa package tambahan. Batang terakhir = hari ini.
class _BarChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;

  const _BarChart({required this.values, required this.labels});

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<double>(0, (a, b) => b > a ? b : a);
    const maxBar = 90.0;
    final lastIdx = values.length - 1;

    return SizedBox(
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      values[i].round().toString(),
                      style: TextStyle(
                        color: values[i] == 0
                            ? AppColors.textHint
                            : AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: maxV == 0 ? 4 : 4 + (values[i] / maxV) * maxBar,
                      decoration: BoxDecoration(
                        color: i == lastIdx
                            ? AppColors.info
                            : AppColors.info.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: TextStyle(
                        color: i == lastIdx
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: i == lastIdx
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentPesananCard extends StatelessWidget {
  final PemesananModel pemesanan;

  const _RecentPesananCard({required this.pemesanan});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pemesanan.namaPelanggan ?? pemesanan.idPelanggan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  pemesanan.namaPelayanan ?? pemesanan.idPelayanan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: pemesanan.statusPemesanan, fontSize: 10),
        ],
      ),
    );
  }
}

class _QuickActionData {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickActionData({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

/// Menu admin: lebar penuh. vertical = ikon di atas teks (untuk layar sempit).
class _QuickAction extends StatelessWidget {
  final _QuickActionData data;
  final bool vertical;

  const _QuickAction({required this.data, required this.vertical});

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: data.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(data.icon, color: data.color, size: 26),
    );
    final text = Text(
      data.label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );

    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: data.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [iconBox, const SizedBox(height: 10), text],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    iconBox,
                    const SizedBox(width: 14),
                    Flexible(child: text),
                  ],
                ),
        ),
      ),
    );
  }
}
