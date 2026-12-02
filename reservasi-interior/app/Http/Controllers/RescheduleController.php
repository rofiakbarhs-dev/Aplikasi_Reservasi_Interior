<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Reschedule;
use App\Models\Pemesanan;
use App\Models\Jadwal;
use App\Services\SlotService; // BARU

class RescheduleController extends Controller
{   
   public function index()
    {
        try {
            // Ambil semua data reschedule beserta relasinya
            $reschedule = Reschedule::with(['pemesanan.jadwal', 'jadwal'])->get();

            $data = $reschedule->map(function ($r) {
                // PROTEKSI AMAN: Cek dulu apakah data pemesanan dan jadwal lama ada di database
                $hasPemesanan = $r->pemesanan ? true : false;
                $hasJadwalLama = ($hasPemesanan && $r->pemesanan->jadwal) ? true : false;
                $hasJadwalBaru = $r->jadwal ? true : false;

                return [
                    'id_reschedule'     => $r->id_reschedule,
                    'tanggal_pengajuan' => $r->tanggal_pengajuan,
                    'alasan'            => $r->alasan,
                    'status_reschedule' => $r->status_reschedule,
                    'id_pemesanan'      => $r->id_pemesanan,
                    'id_jadwal'         => $r->id_jadwal,
                    
                    // Jika pelanggan belum ada relasinya, amankan pakai ID Pemesanan dulu
                    'nama_pelanggan'    => $hasPemesanan && isset($r->pemesanan->pelanggan) 
                                            ? $r->pemesanan->pelanggan->nama 
                                            : 'Order #' . $r->id_pemesanan, 

                    // Detail Jadwal Lama (Aman dari null pointer exception)
                    'tanggal_lama'      => $hasJadwalLama ? $r->pemesanan->jadwal->tanggal : null,
                    'waktu_lama'        => $hasJadwalLama ? $r->pemesanan->jadwal->waktu : null,
                    
                    // Detail Jadwal Baru (Aman dari null pointer exception)
                    'tanggal_baru'      => $hasJadwalBaru ? $r->jadwal->tanggal : null,
                    'waktu_baru'        => $hasJadwalBaru ? $r->jadwal->waktu : null,
                ];
            });

            return response()->json([
                'success' => true,
                'data'    => $data 
            ]);

        } catch (\Exception $e) {
            // Jika ada error internal, return json ini biar ketahuan di Flutter/Browser
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage()
            ], 500);
        }
    }

    // Ambil detail reschedule
    public function show($id)
    {
        $reschedule = Reschedule::find($id);

        if (!$reschedule) {
            return response()->json([
                'success' => false,
                'message' => 'Reschedule tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $reschedule
        ]);
    }

    // Ajukan reschedule baru
    public function store(Request $request)
    {
        $request->validate([
            'id_pemesanan' => 'required',
            'id_jadwal'    => 'required',
            'alasan'       => 'required',
        ]);

        // Cek pemesanan ada atau tidak
        $pemesanan = Pemesanan::find($request->id_pemesanan);

        if (!$pemesanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pemesanan tidak ditemukan'
            ], 404);
        }

        // Cek jadwal baru tersedia atau tidak
        $jadwal = Jadwal::find($request->id_jadwal);

        if (!$jadwal) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        if ($jadwal->status_jadwal == 'Penuh') {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal yang dipilih sudah penuh'
            ], 400);
        }

        // BARU: jadwal baru tidak boleh sama dengan jadwal saat ini
        if ($jadwal->id_jadwal == $pemesanan->id_jadwal) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal baru sama dengan jadwal saat ini'
            ], 400);
        }

        // BARU: cek aturan slot & Fullset (pesanan ini sendiri tidak ikut dihitung)
        $isFullset = SlotService::isFullsetId($pemesanan->id_pelayanan);
        $cek = SlotService::cek($jadwal, $isFullset, $pemesanan->id_pemesanan);

        if (!$cek['tersedia']) {
            return response()->json([
                'success' => false,
                'message' => $cek['alasan'] ?? 'Jadwal yang dipilih tidak tersedia'
            ], 400);
        }

        // Generate ID Reschedule otomatis
        // Format: R280426001
        $tanggal = date('d');
        $bulan   = date('m');
        $tahun   = date('y');
        $count   = Reschedule::count() + 1;
        $nomor   = str_pad($count, 3, '0', STR_PAD_LEFT);
        $id      = 'R' . $tanggal . $bulan . $tahun . $nomor;

        $reschedule = Reschedule::create([
            'id_reschedule'    => $id,
            'tanggal_pengajuan'=> now(),
            'alasan'           => $request->alasan,
            'status_reschedule'=> 'Pending',
            'id_pemesanan'     => $request->id_pemesanan,
            'id_jadwal'        => $request->id_jadwal,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pengajuan reschedule berhasil',
            'data'    => $reschedule
        ], 201);
    }

    // Update status reschedule (setujui/tolak)
    public function update(Request $request, $id)
    {
        $reschedule = Reschedule::find($id);

        if (!$reschedule) {
            return response()->json([
                'success' => false,
                'message' => 'Reschedule tidak ditemukan'
            ], 404);
        }

        // Kalau disetujui, update jadwal di pemesanan
        if ($request->status_reschedule == 'Disetujui') {
            $pemesanan = Pemesanan::find($reschedule->id_pemesanan);
            if ($pemesanan) {
                // BARU: cek ulang slot saat disetujui, karena bisa saja sudah terisi
                // oleh pesanan lain sejak pengajuan dibuat
                $jadwalBaru = Jadwal::find($reschedule->id_jadwal);

                if (!$jadwalBaru) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Jadwal baru tidak ditemukan'
                    ], 404);
                }

                $isFullset = SlotService::isFullsetId($pemesanan->id_pelayanan);
                $cek = SlotService::cek($jadwalBaru, $isFullset, $pemesanan->id_pemesanan);

                if (!$cek['tersedia']) {
                    return response()->json([
                        'success' => false,
                        'message' => 'Tidak bisa disetujui: ' . ($cek['alasan'] ?? 'jadwal sudah tidak tersedia')
                    ], 400);
                }

                $pemesanan->update([
                    'id_jadwal' => $reschedule->id_jadwal
                ]);
            }
        }

        $reschedule->update([
            'status_reschedule' => $request->status_reschedule ?? $reschedule->status_reschedule,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Reschedule berhasil diupdate',
            'data'    => $reschedule
        ]);
    }

    // Hapus reschedule
    public function destroy($id)
    {
        $reschedule = Reschedule::find($id);

        if (!$reschedule) {
            return response()->json([
                'success' => false,
                'message' => 'Reschedule tidak ditemukan'
            ], 404);
        }

        $reschedule->delete();

        return response()->json([
            'success' => true,
            'message' => 'Reschedule berhasil dihapus'
        ]);
    }

    // Ambil reschedule by pemesanan
    public function getByPemesanan($id_pemesanan)
    {
        $reschedule = Reschedule::with([
            'pemesanan.jadwal',
            'jadwal',
        ])->where('id_pemesanan', $id_pemesanan)->get()->map(function ($r) {
            return [
                'id_reschedule'     => $r->id_reschedule,
                'tanggal_pengajuan' => $r->tanggal_pengajuan,
                'alasan'            => $r->alasan,
                'status_reschedule' => $r->status_reschedule,
                'id_pemesanan'      => $r->id_pemesanan,
                'id_jadwal'         => $r->id_jadwal,
                'jadwal_lama' => $r->pemesanan?->jadwal ? [
                    'id_jadwal' => $r->pemesanan->jadwal->id_jadwal,
                    'tanggal'   => $r->pemesanan->jadwal->tanggal,
                    'waktu'     => $r->pemesanan->jadwal->waktu,
                ] : null,
                'jadwal_baru' => $r->jadwal ? [
                    'id_jadwal' => $r->jadwal->id_jadwal,
                    'tanggal'   => $r->jadwal->tanggal,
                    'waktu'     => $r->jadwal->waktu,
                ] : null,
            ];
        });

        return response()->json([
            'success' => true,
            'data'    => $reschedule
        ]);
    }
}