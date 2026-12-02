<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Pemesanan;
use App\Models\Jadwal;
use App\Services\SlotService;
use Illuminate\Support\Facades\DB;

class PemesananController extends Controller
{
    // Ambil semua pemesanan
    public function index()
    {
        try {
            $pemesanan = Pemesanan::all();

            $pemesanan->map(function ($p) {
                $pelanggan = DB::table('pelanggan')->where('id_pelanggan', $p->id_pelanggan)->first();
                $p->nama_pelanggan = $pelanggan ? $pelanggan->nama : '-';

                $pelayanan = DB::table('pelayanan')->where('id_pelayanan', $p->id_pelayanan)->first();
                if ($pelayanan) {
                    $p->nama_pelayanan = $pelayanan->nama_pelayanan;
                    $p->harga_pelayanan = (double) ($pelayanan->harga ?? 0);
                } else {
                    $p->nama_pelayanan = '-';
                    $p->harga_pelayanan = 0;
                }

                $jadwal = DB::table('jadwal')->where('id_jadwal', $p->id_jadwal)->first();
                $p->tanggal_jadwal = $jadwal ? $jadwal->tanggal : null;
                $p->waktu_jadwal   = $jadwal ? $jadwal->waktu : null;

                $pembayaran = DB::table('pembayaran')->where('id_pemesanan', $p->id_pemesanan)->first();
                $p->status_pembayaran = $pembayaran ? $pembayaran->status_pembayaran : 'Belum Lunas';
                $p->id_pembayaran     = $pembayaran ? $pembayaran->id_pembayaran : null;
                return $p;
            });

            return response()->json([
                'success' => true,
                'data'    => $pemesanan
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }

    // Ambil detail pemesanan
    public function show($id)
    {
        $pemesanan = Pemesanan::find($id);

        if (!$pemesanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pemesanan tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $pemesanan
        ]);
    }

    // Tambah pemesanan baru
    public function store(Request $request)
    {
        $request->validate([
            'id_pelanggan' => 'required',
            'id_jadwal'    => 'required',
            'id_pelayanan' => 'required',
        ]);

        $jadwal = Jadwal::find($request->id_jadwal);

        if (!$jadwal) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        // Cek bentrok sesuai aturan slot & Fullset
        $isFullset = SlotService::isFullsetId($request->id_pelayanan);
        $cek = SlotService::cek($jadwal, $isFullset);

        if (!$cek['tersedia']) {
            return response()->json([
                'success' => false,
                'message' => $cek['alasan'] ?? 'Jadwal tidak tersedia'
            ], 400);
        }

        $bulan = date('m');
        $tahun = date('y');
        $count = Pemesanan::count() + 1;
        $nomor = str_pad($count, 3, '0', STR_PAD_LEFT);
        $id    = 'PS' . $bulan . $tahun . $nomor;

        $pemesanan = Pemesanan::create([
            'id_pemesanan'     => $id,
            'tanggal_pemesanan'=> now(),
            'status_pemesanan' => 'Pending',
            'catatan'          => $request->catatan,
            'id_pelanggan'     => $request->id_pelanggan,
            'id_jadwal'        => $request->id_jadwal,
            'id_pelayanan'     => $request->id_pelayanan,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pemesanan berhasil dibuat',
            'data'    => $pemesanan
        ], 201);
    }

    // Update status pemesanan (konfirmasi/batalkan)
    // Status slot dihitung otomatis dari pesanan aktif, jadi Batal otomatis membuka slot lagi.
    public function update(Request $request, $id)
    {
        $pemesanan = Pemesanan::find($id);

        if (!$pemesanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pemesanan tidak ditemukan'
            ], 404);
        }

        $validStatus = ['Pending', 'Konfirmasi', 'Proses', 'Selesai', 'Batal'];
        $newStatus = $request->status_pemesanan ?? $pemesanan->status_pemesanan;

        if (!in_array($newStatus, $validStatus)) {
            return response()->json([
                'success' => false,
                'message' => 'Status tidak valid: ' . $newStatus
            ], 422);
        }

        $pemesanan->update([
            'status_pemesanan' => $newStatus,
            'catatan'          => $request->catatan ?? $pemesanan->catatan,
        ]);

        $pembayaran = DB::table('pembayaran')->where('id_pemesanan', $pemesanan->id_pemesanan)->first();
        $pemesanan->status_pembayaran = $pembayaran ? $pembayaran->status_pembayaran : 'Belum Lunas';
        $pemesanan->id_pembayaran     = $pembayaran ? $pembayaran->id_pembayaran : null;

        return response()->json([
            'success' => true,
            'message' => 'Pemesanan berhasil diupdate',
            'data'    => $pemesanan
        ]);
    }

    // Hapus pemesanan (tabel jadwal tidak disentuh)
    public function destroy($id)
    {
        $pemesanan = Pemesanan::find($id);

        if (!$pemesanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pemesanan tidak ditemukan'
            ], 404);
        }

        $pemesanan->delete();

        return response()->json([
            'success' => true,
            'message' => 'Pemesanan berhasil dihapus'
        ]);
    }

    // Ambil pemesanan by pelanggan
    public function getByPelanggan($id_pelanggan)
    {
        try {
            $pemesanan = Pemesanan::where('id_pelanggan', $id_pelanggan)->get();

            $pemesanan->map(function ($p) {
                $pelanggan = DB::table('pelanggan')->where('id_pelanggan', $p->id_pelanggan)->first();
                $p->nama_pelanggan = $pelanggan ? $pelanggan->nama : '-';

                $jadwal = DB::table('jadwal')->where('id_jadwal', $p->id_jadwal)->first();
                $p->tanggal_jadwal = $jadwal ? $jadwal->tanggal : '-';
                $p->waktu_jadwal = $jadwal ? $jadwal->waktu : '-';

                $pelayanan = DB::table('pelayanan')->where('id_pelayanan', $p->id_pelayanan)->first();
                if ($pelayanan) {
                    $p->nama_pelayanan = $pelayanan->nama_pelayanan;
                    $p->harga_pelayanan = (double) ($pelayanan->harga ?? 0);
                } else {
                    $p->nama_pelayanan = '-';
                    $p->harga_pelayanan = 0;
                }

                $pembayaran = DB::table('pembayaran')->where('id_pemesanan', $p->id_pemesanan)->first();
                $p->status_pembayaran = $pembayaran ? $pembayaran->status_pembayaran : 'Belum Lunas';
                $p->id_pembayaran     = $pembayaran ? $pembayaran->id_pembayaran : null;
                return $p;
            });

            return response()->json([
                'success' => true,
                'data'    => $pemesanan
            ]);

        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }
}