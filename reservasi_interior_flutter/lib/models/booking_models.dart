class JadwalModel {
  final String idJadwal;
  final String tanggal;
  final String waktu;
  final int kapasitas;
  final String statusJadwal;

  // Status slot dari backend (SlotService)
  final bool tersedia;
  final String? alasan;
  final int terpakai;
  final String? info; // BARU: info hari pengerjaan Fullset

  JadwalModel({
    required this.idJadwal,
    required this.tanggal,
    required this.waktu,
    required this.kapasitas,
    required this.statusJadwal,
    this.tersedia = true,
    this.alasan,
    this.terpakai = 0,
    this.info, // BARU
  });

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    final status = json['status_jadwal'] ?? 'Tersedia';
    final t = json['tersedia'];

    return JadwalModel(
      idJadwal: json['id_jadwal'] ?? '',
      tanggal: json['tanggal'] ?? '',
      waktu: json['waktu'] ?? '',
      kapasitas: json['kapasitas'] is int
          ? json['kapasitas']
          : int.tryParse(json['kapasitas'].toString()) ?? 0,
      statusJadwal: status,
      // kalau backend belum kirim field "tersedia", pakai status_jadwal
      tersedia: t == null ? status != 'Penuh' : (t == true || t == 1),
      alasan: json['alasan'],
      terpakai: json['terpakai'] is int
          ? json['terpakai']
          : int.tryParse('${json['terpakai'] ?? 0}') ?? 0,
      info: json['info'], // BARU
    );
  }

  // Dipakai layar admin (tidak diubah)
  bool get isAvailable => statusJadwal != 'Penuh';

  // Dipakai layar pelanggan: lolos status admin DAN aturan slot/Fullset
  bool get bisaDipilih => isAvailable && tersedia;
}

class PemesananModel {
  final String idPemesanan;
  final String tanggalPemesanan;
  final String statusPemesanan;
  final String? catatan;
  final String idPelanggan;
  final String idJadwal;
  final String idPelayanan;

  // Joined data (opsional, dari eager loading)
  final String? namaPelayanan;
  final String? statusPembayaran;
  final String? idPembayaran;
  final String? tanggalJadwal;
  final String? waktuJadwal;
  final dynamic hargaPelayanan;
  final String? namaPelanggan;

  PemesananModel({
    required this.idPemesanan,
    required this.tanggalPemesanan,
    required this.statusPemesanan,
    this.catatan,
    required this.idPelanggan,
    required this.idJadwal,
    required this.idPelayanan,
    this.namaPelayanan,
    this.statusPembayaran,
    this.idPembayaran,
    this.tanggalJadwal,
    this.waktuJadwal,
    this.hargaPelayanan,
    this.namaPelanggan,
  });

  factory PemesananModel.fromJson(Map<String, dynamic> json) {
    return PemesananModel(
      idPemesanan: json['id_pemesanan'] ?? '',
      tanggalPemesanan: json['tanggal_pemesanan'] ?? '',
      statusPemesanan: json['status_pemesanan'] ?? 'Pending',
      catatan: json['catatan'],
      idPelanggan: json['id_pelanggan'] ?? '',
      idJadwal: json['id_jadwal'] ?? '',
      idPelayanan: json['id_pelayanan'] ?? '',
      namaPelayanan:
          json['nama_pelayanan'] ?? json['pelayanan']?['nama_pelayanan'],
      tanggalJadwal: json['tanggal_jadwal'] ?? json['jadwal']?['tanggal'],
      waktuJadwal: json['waktu_jadwal'] ?? json['jadwal']?['waktu'],
      hargaPelayanan: json['harga_pelayanan'] ?? json['pelayanan']?['harga'],
      namaPelanggan: json['nama_pelanggan'] ?? json['pelanggan']?['nama'],
      statusPembayaran: json['status_pembayaran'],
      idPembayaran: json['id_pembayaran'],
    );
  }
}

class PembayaranModel {
  final String idPembayaran;
  final String tanggalPembayaran;
  final dynamic totalBayar;
  final String statusPembayaran;
  final String? buktiPembayaran;
  final String idPemesanan;
  final String? metodePembayaran;

  // ==========================================
  // KUNCI PERBAIKAN: Tambahkan variabel baru ini
  // ==========================================
  final String? namaPelanggan;

  PembayaranModel({
    required this.idPembayaran,
    required this.tanggalPembayaran,
    required this.totalBayar,
    required this.statusPembayaran,
    this.buktiPembayaran,
    required this.idPemesanan,
    this.metodePembayaran,

    // Masukkan ke constructor juga
    this.namaPelanggan,
  });

  factory PembayaranModel.fromJson(Map<String, dynamic> json) {
    return PembayaranModel(
      idPembayaran: json['id_pembayaran'] ?? '',
      tanggalPembayaran: json['tanggal_pembayaran'] ?? '',
      totalBayar: json['total_bayar'] ?? 0,
      statusPembayaran: json['status_pembayaran'] ?? '',
      buktiPembayaran: json['bukti_pembayaran'],
      idPemesanan: json['id_pemesanan'] ?? '',
      metodePembayaran: json['metode_pembayaran'],

      // ==========================================
      // KUNCI PERBAIKAN: Ambil key json dari Laravel
      // ==========================================
      namaPelanggan:
          json['nama_pelanggan'] ?? json['pemesanan']?['pelanggan']?['nama'],
    );
  }
}

class RescheduleModel {
  final String idReschedule;
  final String idPemesanan;
  final String idJadwalBaru;
  final String alasan;
  final String statusReschedule;
  final String tanggalPengajuan;

  // Joined data
  final String? tanggalLama;
  final String? waktuLama;
  final String? tanggalBaru;
  final String? waktuBaru;
  final String? namaPelanggan;
  final String? namaPelayanan;

  RescheduleModel({
    required this.idReschedule,
    required this.idPemesanan,
    required this.idJadwalBaru,
    required this.alasan,
    required this.statusReschedule,
    required this.tanggalPengajuan,
    this.tanggalLama,
    this.waktuLama,
    this.tanggalBaru,
    this.waktuBaru,
    this.namaPelanggan,
    this.namaPelayanan,
  });

  factory RescheduleModel.fromJson(Map<String, dynamic> json) {
    return RescheduleModel(
      idReschedule: json['id_reschedule'] ?? '',
      idPemesanan: json['id_pemesanan'] ?? '',
      idJadwalBaru: json['id_jadwal_baru'] ?? '',
      alasan: json['alasan'] ?? '',
      statusReschedule: json['status_reschedule'] ?? 'Pending',
      tanggalPengajuan: json['tanggal_pengajuan'] ?? '',
      tanggalLama: json['tanggal_lama'],
      waktuLama: json['waktu_lama'],
      tanggalBaru: json['tanggal_baru'] ?? json['jadwal_baru']?['tanggal'],
      waktuBaru: json['waktu_baru'] ?? json['jadwal_baru']?['waktu'],
      namaPelanggan:
          json['nama_pelanggan'] ?? json['pemesanan']?['pelanggan']?['nama'],
      namaPelayanan: json['nama_pelayanan'],
    );
  }
}
