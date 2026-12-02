class PelangganModel {
  final String idPelanggan;
  final String nama;
  final String email;
  final String? noHp;
  final String? alamat;
  final String username;
  final String password;

  PelangganModel({
    required this.idPelanggan,
    required this.nama,
    required this.email,
    this.noHp,
    this.alamat,
    required this.username,
    required this.password,
  });

  factory PelangganModel.fromJson(Map<String, dynamic> json) {
    return PelangganModel(
      idPelanggan: json['id_pelanggan'] ?? '',
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      noHp: json['no_hp'],
      alamat: json['alamat'],
      username: json['username'] ?? '',
      password: json['password'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id_pelanggan': idPelanggan,
    'nama': nama,
    'email': email,
    'no_hp': noHp,
    'alamat': alamat,
    'username': username,
    'password': password,
  };
}
