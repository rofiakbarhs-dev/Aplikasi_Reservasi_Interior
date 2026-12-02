import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;

  static Map<String, String> get headers => {
    "Accept": "application/json",
    "Content-Type": "application/json",
  };

  // ==================== AUTH ====================

  static Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String username,
    required String password,
    required String alamat,
    String? noHp,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: headers,
      body: jsonEncode({
        'nama': nama,
        'email': email,
        'username': username,
        'password': password,
        'alamat': alamat,
        'no_hp': ?noHp,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> loginPelanggan({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login/pelanggan"),
      headers: headers,
      body: jsonEncode({'username': username, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> loginAdmin({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login/admin"),
      headers: headers,
      body: jsonEncode({'username': username, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  // ==================== PELAYANAN ====================

  static Future<Map<String, dynamic>> getPelayanan() async {
    final response = await http.get(
      Uri.parse("$baseUrl/pelayanan"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getPelayananById(String id) async {
    final response = await http.get(
      Uri.parse("$baseUrl/pelayanan/$id"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createPelayanan(
    Map<String, dynamic> data, {
    String? gambarPath, // path file — dipakai di Android/iOS
    Uint8List? gambarBytes, // bytes — dipakai di Flutter Web
    String? gambarName, // nama file asli
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/pelayanan"),
    );
    request.headers['Accept'] = 'application/json';

    data.forEach((key, value) {
      if (value != null) request.fields[key] = value.toString();
    });

    // Flutter Web pakai bytes, Android/iOS pakai path
    if (gambarBytes != null && gambarName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambarBytes,
          filename: gambarName,
        ),
      );
    } else if (gambarPath != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', gambarPath),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePelayanan(
    String id,
    Map<String, dynamic> data, {
    String? gambarPath,
    Uint8List? gambarBytes,
    String? gambarName,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      Uri.parse("$baseUrl/pelayanan/$id"),
    );
    request.headers['Accept'] = 'application/json';
    request.fields['_method'] = 'PUT';

    data.forEach((key, value) {
      if (value != null) request.fields[key] = value.toString();
    });

    if (gambarBytes != null && gambarName != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          gambarBytes,
          filename: gambarName,
        ),
      );
    } else if (gambarPath != null) {
      request.files.add(
        await http.MultipartFile.fromPath('gambar', gambarPath),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deletePelayanan(String id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/pelayanan/$id"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // ==================== JADWAL ====================

  // BARU: tambah parameter idPemesanan (dipakai layar reschedule)
  static Future<Map<String, dynamic>> getJadwal({
    String? idPelayanan,
    String? idPemesanan,
  }) async {
    final params = <String, String>{
      if (idPelayanan != null && idPelayanan.isNotEmpty)
        'id_pelayanan': idPelayanan,
      if (idPemesanan != null && idPemesanan.isNotEmpty)
        'id_pemesanan': idPemesanan,
    };
    final uri = Uri.parse(
      "$baseUrl/jadwal",
    ).replace(queryParameters: params.isEmpty ? null : params);
    final response = await http.get(uri, headers: headers);
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createJadwal(
    Map<String, dynamic> data,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/jadwal"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateJadwal(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/jadwal/$id"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> deleteJadwal(String id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/jadwal/$id"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  // ==================== PEMESANAN ====================

  static Future<Map<String, dynamic>> getPemesanan() async {
    final response = await http.get(
      Uri.parse("$baseUrl/pemesanan"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getPemesananByPelanggan(
    String idPelanggan,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl/pemesanan/pelanggan/$idPelanggan"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getPemesananById(String id) async {
    final response = await http.get(
      Uri.parse("$baseUrl/pemesanan/$id"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> createPemesanan({
    required String idPelanggan,
    required String idJadwal,
    required String idPelayanan,
    String? catatan,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/pemesanan"),
      headers: headers,
      body: jsonEncode({
        'id_pelanggan': idPelanggan,
        'id_jadwal': idJadwal,
        'id_pelayanan': idPelayanan,
        if (catatan != null && catatan.isNotEmpty) 'catatan': catatan,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePemesanan(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/pemesanan/$id"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // ==================== PEMBAYARAN ====================

  static Future<Map<String, dynamic>> createPembayaran({
    required String idPemesanan,
    required dynamic totalBayar,
    required String buktiPembayaran,
    String? metodePembayaran,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/pembayaran"),
      headers: headers,
      body: jsonEncode({
        'id_pemesanan': idPemesanan,
        'total_bayar': totalBayar,
        'bukti_pembayaran': buktiPembayaran,
        'metode_pembayaran': ?metodePembayaran,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getPembayaranByPemesanan(
    String idPemesanan,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl/pembayaran/pemesanan/$idPemesanan"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getAllPembayaran() async {
    final response = await http.get(
      Uri.parse("$baseUrl/pembayaran"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePembayaran(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/pembayaran/$id"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // ==================== RESCHEDULE ====================

  static Future<Map<String, dynamic>> createReschedule({
    required String idPemesanan,
    required String idJadwalBaru,
    required String alasan,
    required String tanggalPengajuan,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/reschedule"),
      headers: headers,
      body: jsonEncode({
        'id_pemesanan': idPemesanan,
        'id_jadwal': idJadwalBaru,
        'alasan': alasan,
        'tanggal_pengajuan': tanggalPengajuan,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getReschedule() async {
    final response = await http.get(
      Uri.parse("$baseUrl/reschedule"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> getRescheduleByPemesanan(
    String idPemesanan,
  ) async {
    final response = await http.get(
      Uri.parse("$baseUrl/reschedule/pemesanan/$idPemesanan"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updateReschedule(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/reschedule/$id"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  // ==================== PELANGGAN ====================

  static Future<Map<String, dynamic>> getAllPelanggan() async {
    final response = await http.get(
      Uri.parse("$baseUrl/pelanggan"),
      headers: headers,
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePelanggan(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/pelanggan/$id"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> updatePassword(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/pelanggan/$id/password"),
      headers: headers,
      body: jsonEncode(data),
    );
    return jsonDecode(response.body);
  }
}
