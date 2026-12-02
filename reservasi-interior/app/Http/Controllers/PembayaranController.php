<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Pembayaran;
use App\Models\Pemesanan;
// KUNCI PENTING: Tambahkan baris DB di bawah ini jika belum ada
use Illuminate\Support\Facades\DB; 

class PembayaranController extends Controller
{
  // Ambil semua pembayaran
    public function index()
    {
        try {
            $pembayaran = Pembayaran::all();
            
            $pembayaran->map(function ($p) {
                $p->total_bayar = (double) $p->total_bayar;

                // =======================================================
                // KUNCI UTAMA: Ambil kolom metode_pembayaran dari database
                // =======================================================
                $p->metode_pembayaran = $p->metode_pembayaran ?? 'Transfer';

                // Ambil data pemesanan terkait untuk nama pelanggan
                $pemesanan = \DB::table('pemesanan')->where('id_pemesanan', $p->id_pemesanan)->first();
                if ($pemesanan) {
                    $pelanggan = \DB::table('pelanggan')->where('id_pelanggan', $pemesanan->id_pelanggan)->first();
                    $p->nama_pelanggan = $pelanggan ? $pelanggan->nama : '-';
                } else {
                    $p->nama_pelanggan = '-';
                }
                return $p;
            });

            return response()->json([
                'success' => true,
                'data'    => $pembayaran
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }
    // ... fungsi show, store, dll ke bawah biarkan saja tetap sama ...
    // Ambil detail pembayaran
    public function show($id)
    {
        $pembayaran = Pembayaran::find($id);

        if (!$pembayaran) {
            return response()->json([
                'success' => false,
                'message' => 'Pembayaran tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $pembayaran
        ]);
    }

    // Tambah pembayaran baru
    public function store(Request $request)
    {
        $request->validate([
            'id_pemesanan'    => 'required',
            'total_bayar'     => 'required|numeric',
            'bukti_pembayaran'=> 'required',
        ]);

        // Cek pemesanan ada atau tidak
        $pemesanan = Pemesanan::find($request->id_pemesanan);

        if (!$pemesanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pemesanan tidak ditemukan'
            ], 404);
        }

        // 1. Ambil format tanggal hari ini
$tanggalHariIni = date('dmy'); // Hasil: 190526 (Hari-Bulan-Tahun)

// 2. Cari data pembayaran terakhir yang ID-nya diawali dengan 'B' + tanggal hari ini
$lastPembayaran = Pembayaran::where('id_pembayaran', 'LIKE', 'B' . $tanggalHariIni . '%')
    ->orderBy('id_pembayaran', 'desc')
    ->first();

if ($lastPembayaran) {
    // Jika hari ini sudah ada transaksi, ambil 3 digit angka terakhir dari ID-nya
    // Misal dari 'B190526007' kita potong ambil '007'
    $lastNomorUrut = intval(substr($lastPembayaran->id_pembayaran, -3));
    $nextNomorUrut = $lastNomorUrut + 1;
} else {
    // Jika hari ini belum ada transaksi sama sekali, mulai dari 1
    $nextNomorUrut = 1;
}

// 3. Gabungkan menjadi ID baru dengan padding 3 digit (001, 002, dst)
$nomor = str_pad($nextNomorUrut, 3, '0', STR_PAD_LEFT);
$id    = 'B' . $tanggalHariIni . $nomor;

// Variabel $id siap dimasukkan ke database!

        $isCash = $request->metode_pembayaran === 'Cash on Service';
        $statusBayar = $isCash ? 'Belum Lunas' : 'Lunas';

        $pembayaran = Pembayaran::create([
            'id_pembayaran'    => $id,
            'tanggal_pembayaran'=> now(),
            'total_bayar'      => $request->total_bayar,
            'status_pembayaran'=> $statusBayar,
            'bukti_pembayaran' => $request->bukti_pembayaran,
            'id_pemesanan'     => $request->id_pemesanan,
            'metode_pembayaran' => $request->metode_pembayaran,
        ]);

        // Update status pemesanan menjadi konfirmasi
        $pemesanan->update([
            'status_pemesanan' => 'Konfirmasi'
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pembayaran berhasil',
            'data'    => $pembayaran
        ], 201);
    }

    // Update pembayaran
    public function update(Request $request, $id)
    {
        $pembayaran = Pembayaran::find($id);

        if (!$pembayaran) {
            return response()->json([
                'success' => false,
                'message' => 'Pembayaran tidak ditemukan'
            ], 404);
        }

        $pembayaran->update([
            'status_pembayaran' => $request->status_pembayaran ?? $pembayaran->status_pembayaran,
            'bukti_pembayaran'  => $request->bukti_pembayaran ?? $pembayaran->bukti_pembayaran,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pembayaran berhasil diupdate',
            'data'    => $pembayaran
        ]);
    }

    // Ambil pembayaran by pemesanan
    public function getByPemesanan($id_pemesanan)
    {
        $pembayaran = Pembayaran::where('id_pemesanan', $id_pemesanan)->first();

        if (!$pembayaran) {
            return response()->json([
                'success' => false,
                'message' => 'Pembayaran tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $pembayaran
        ]);
    }
}