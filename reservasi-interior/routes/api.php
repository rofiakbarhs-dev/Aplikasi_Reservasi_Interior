<?php
 
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\PelangganController;
use App\Http\Controllers\PelayananController;
use App\Http\Controllers\JadwalController;
use App\Http\Controllers\PemesananController;
use App\Http\Controllers\PembayaranController;
use App\Http\Controllers\RescheduleController;
 
// Image proxy - serve gambar dengan CORS (melewati Laravel middleware)
// PENTING: baca langsung dari storage/app/public, JANGAN dari public_path(),
// karena public_path('storage/...') hanya bekerja jika symlink storage:link
// sudah dibuat. Dengan storage_path('app/public/...') kita baca file aslinya
// langsung, tanpa bergantung pada symlink sama sekali.
Route::get('/image/{folder}/{filename}', function ($folder, $filename) {
    // filename dari URL sudah otomatis di-decode oleh Laravel (%20 -> spasi),
    // tapi tetap trim untuk jaga-jaga ada whitespace tak sengaja.
    $folder = trim($folder);
    $filename = trim($filename);
 
    $path = storage_path('app/public/' . $folder . '/' . $filename);
 
    if (!file_exists($path)) {
        return response()->json([
            'error' => 'Image not found',
            'path_dicari' => $path, // sementara untuk debugging, bisa dihapus nanti
        ], 404);
    }
 
    $ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
    $mimes = [
        'png'  => 'image/png',
        'jpg'  => 'image/jpeg',
        'jpeg' => 'image/jpeg',
        'gif'  => 'image/gif',
        'webp' => 'image/webp',
    ];
    $mime = $mimes[$ext] ?? 'application/octet-stream';
    return response()->file($path, [
        'Content-Type' => $mime,
    ]);
});
 
// Auth Routes
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login/pelanggan', [AuthController::class, 'loginPelanggan']);
Route::post('/login/admin', [AuthController::class, 'loginAdmin']);
 
// Pelanggan Routes
Route::apiResource('/pelanggan', PelangganController::class);
 
// Pelayanan Routes
Route::apiResource('/pelayanan', PelayananController::class);
 
// Jadwal Routes
Route::apiResource('/jadwal', JadwalController::class);
 
// Pemesanan Routes
Route::get('/pemesanan/pelanggan/{id_pelanggan}',
    [PemesananController::class, 'getByPelanggan']);
Route::apiResource('/pemesanan', PemesananController::class);
 
// Pembayaran Routes
Route::get('/pembayaran/pemesanan/{id_pemesanan}',
    [PembayaranController::class, 'getByPemesanan']);
Route::apiResource('/pembayaran', PembayaranController::class);
 
// Reschedule Routes
Route::get('/reschedule/pemesanan/{id_pemesanan}',
    [RescheduleController::class, 'getByPemesanan']);
Route::apiResource('/reschedule', RescheduleController::class);
 