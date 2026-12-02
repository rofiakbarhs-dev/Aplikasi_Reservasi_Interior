<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Jadwal;
use App\Services\SlotService;

class JadwalController extends Controller
{
    // Ambil semua jadwal beserta status slot yang dihitung dari pesanan aktif.
    // Opsional: ?id_pelayanan=XXX supaya aturan Fullset dipakai untuk layanan tsb.
    public function index(Request $request)
    {
        $forFullset = $request->filled('id_pelayanan')
            ? SlotService::isFullsetId($request->id_pelayanan)
            : false;

        $jadwal = Jadwal::all();
        $hasil  = SlotService::evaluate($jadwal, $forFullset, $request->input('id_pemesanan'));

        $data = $jadwal->map(function ($j) use ($hasil) {
            $r   = $hasil[$j->id_jadwal];
            $arr = $j->toArray();
            $arr['status_jadwal'] = $r['tersedia'] ? 'Tersedia' : 'Penuh';
            $arr['alasan']        = $r['alasan'];
            $arr['terpakai']      = $r['terpakai'];
            $arr['info']          = $r['info'] ?? null; // BARU: info hari pengerjaan Fullset
            return $arr;
        })->values();

        return response()->json([
            'success' => true,
            'data'    => $data
        ]);
    }

    // Ambil detail jadwal
    public function show($id)
    {
        $jadwal = Jadwal::find($id);

        if (!$jadwal) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $jadwal
        ]);
    }

    // Tambah jadwal baru
    public function store(Request $request)
    {
        $request->validate([
            'tanggal'   => 'required|date',
            'waktu'     => 'required',
            'kapasitas' => 'required|numeric',
        ]);

        // Format ID: SN27042610
        $hari = ['Minggu','SN','SL','RB','KM','JM','ST'];
        $hariIni = $hari[date('w', strtotime($request->tanggal))];
        $tanggal = date('d', strtotime($request->tanggal));
        $bulan   = date('m', strtotime($request->tanggal));
        $tahun   = date('y', strtotime($request->tanggal));
        $jam     = date('H', strtotime($request->waktu));
        $id      = $hariIni . $tanggal . $bulan . $tahun . $jam;

        $jadwal = Jadwal::create([
            'id_jadwal'    => $id,
            'tanggal'      => $request->tanggal,
            'waktu'        => $request->waktu,
            'kapasitas'    => $request->kapasitas,
            'status_jadwal'=> $request->status_jadwal ?? 'Tersedia',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil ditambahkan',
            'data'    => $jadwal
        ], 201);
    }

    // Update jadwal
    public function update(Request $request, $id)
    {
        $jadwal = Jadwal::find($id);

        if (!$jadwal) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        $jadwal->update([
            'tanggal'      => $request->tanggal ?? $jadwal->tanggal,
            'waktu'        => $request->waktu ?? $jadwal->waktu,
            'kapasitas'    => $request->kapasitas ?? $jadwal->kapasitas,
            'status_jadwal'=> $request->status_jadwal ?? $jadwal->status_jadwal,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil diupdate',
            'data'    => $jadwal
        ]);
    }

    // Hapus jadwal
    public function destroy($id)
    {
        $jadwal = Jadwal::find($id);

        if (!$jadwal) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak ditemukan'
            ], 404);
        }

        if ($jadwal->pemesanan()->exists()) {
            return response()->json([
                'success' => false,
                'message' => 'Jadwal tidak bisa dihapus karena sudah memiliki pemesanan.'
            ], 409);
        }

        try {
            $jadwal->delete();
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => 'Gagal menghapus jadwal: ' . $e->getMessage()
            ], 500);
        }

        return response()->json([
            'success' => true,
            'message' => 'Jadwal berhasil dihapus'
        ]);
    }
}