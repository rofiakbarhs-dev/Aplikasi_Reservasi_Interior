  class AppConstants {
    // API Base URL - ganti sesuai environment
    // Flutter Web: http://127.0.0.1:8000/api
    // Android Emulator: http://10.0.2.2:8000/api
    // Physical device: http://IP_KOMPUTER:8000/api
    static const String baseUrl = "http://127.0.0.1:8000/api";

    // URL untuk akses file gambar yang diupload ke Laravel storage
    // Flutter Web: http://127.0.0.1:8000/storage/pelayanan
    // Android Emulator: http://10.0.2.2:8000/storage/pelayanan
    // Physical device: http://IP_KOMPUTER:8000/storage/pelayanan
    static const String storageUrl = "http://127.0.0.1:8000/api/image/pelayanan";

    // App Info
    static const String appName = "CarInterior";
    static const String appTagline = "Premium Car Interior Services";

    // Storage Keys
    static const String keyUserId = "user_id";
    static const String keyUserName = "user_name";
    static const String keyUserEmail = "user_email";
    static const String keyUserRole = "user_role"; // 'pelanggan' atau 'admin'
    static const String keyIsLoggedIn = "is_logged_in";

    // Status Pemesanan
    static const String statusPending = "Pending";
    static const String statusKonfirmasi = "Konfirmasi";
    static const String statusProses = "Proses";
    static const String statusSelesai = "Selesai";
    static const String statusBatal = "Batal";

    // Status Pembayaran
    static const String pembayaranLunas = "Lunas";
    static const String pembayaranBelumLunas = "Belum Lunas";
    static const String pembayaranRefund = "Refund";

    // Status Jadwal
    static const String jadwalTersedia = "Tersedia";
    static const String jadwalPenuh = "Penuh";

    // Payment Methods
    static const String paymentBankTransfer = "Bank Transfer";
    static const String paymentCash = "Cash on Service";
    static const String paymentEWallet = "E-Wallet";

    // Metode Pembayaran Icons
    static const Map<String, String> bankInfo = {
      "Bank Name": "ABC Bank",
      "Account Number": "1234-5678-9012",
      "Account Name": "CarInterior Services",
    };
  }