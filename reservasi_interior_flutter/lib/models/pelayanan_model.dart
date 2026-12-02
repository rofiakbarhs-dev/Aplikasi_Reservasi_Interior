class PelayananModel {
  final String idPelayanan;
  final String namaPelayanan;
  final String deskripsi;
  final dynamic harga;
  final String durasi;
  final String? statusPelayanan;
  final String? gambar;

  PelayananModel({
    required this.idPelayanan,
    required this.namaPelayanan,
    required this.deskripsi,
    required this.harga,
    required this.durasi,
    this.statusPelayanan,
    this.gambar,
  });

  factory PelayananModel.fromJson(Map<String, dynamic> json) {
    return PelayananModel(
      idPelayanan: json['id_pelayanan'] ?? '',
      namaPelayanan: json['nama_pelayanan'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      // harga bisa String ("150000.00") atau num, handle keduanya
      harga: json['harga'] is String
          ? num.tryParse(json['harga']) ?? 0
          : json['harga'] ?? 0,
      // durasi dari DB bertipe int, konversi ke String supaya tidak crash
      durasi: json['durasi']?.toString() ?? '0',
      statusPelayanan: json['status_pelayanan'],
      gambar: json['gambar'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id_pelayanan': idPelayanan,
    'nama_pelayanan': namaPelayanan,
    'deskripsi': deskripsi,
    'harga': harga,
    'durasi': durasi,
    'status_pelayanan': statusPelayanan,
    'gambar': gambar,
  };

  // Fix bug: toLowerCase() lalu bandingkan huruf kecil semua
  bool get isAvailable =>
      statusPelayanan == null ||
      statusPelayanan!.toLowerCase() == 'aktif';
}