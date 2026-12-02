<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Pelayanan;
use Illuminate\Support\Facades\Storage;

class PelayananController extends Controller
{
    // Ambil semua pelayanan
    public function index()
    {
        $pelayanan = Pelayanan::all();
        return response()->json([
            'success' => true,
            'data'    => $pelayanan
        ]);
    }

    // Ambil detail pelayanan
    public function show($id)
    {
        $pelayanan = Pelayanan::find($id);

        if (!$pelayanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pelayanan tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $pelayanan
        ]);
    }

    // Tambah pelayanan baru
    public function store(Request $request)
    {
        $request->validate([
            'nama_pelayanan' => 'required',
            'harga'          => 'required|numeric',
            'durasi'         => 'required|numeric',
            'gambar'         => 'nullable|image|mimes:jpeg,png,jpg|max:2048',
        ]);

        // Generate ID Pelayanan otomatis
        $count = Pelayanan::count() + 1;
        $nomor = str_pad($count, 3, '0', STR_PAD_LEFT);
        $id = 'PLPM' . $nomor;

        $namaGambar = '';
        if ($request->hasFile('gambar')) {
            $file      = $request->file('gambar');
            $namaGambar = time() . '_' . $file->getClientOriginalName();

            // Buat folder jika belum ada
            $folder = public_path('storage/pelayanan');
            if (!file_exists($folder)) {
                mkdir($folder, 0755, true);
            }

            // Pindahkan file langsung ke public/storage/pelayanan
            $file->move($folder, $namaGambar);
        }

        $pelayanan = Pelayanan::create([
            'id_pelayanan'    => $id,
            'nama_pelayanan'  => $request->nama_pelayanan,
            'deskripsi'       => $request->deskripsi ?? '',
            'harga'           => $request->harga,
            'durasi'          => $request->durasi,
            'status_pelayanan'=> $request->status_pelayanan ?? 'Aktif',
            'gambar'          => $namaGambar,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pelayanan berhasil ditambahkan',
            'data'    => $pelayanan
        ], 201);
    }

    // Update pelayanan
    public function update(Request $request, $id)
    {
        $pelayanan = Pelayanan::find($id);

        if (!$pelayanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pelayanan tidak ditemukan'
            ], 404);
        }

        $request->validate([
        'gambar' => 'nullable|image|mimes:jpeg,png,jpg|max:2048',]);

        if ($request->hasFile('gambar')) {
            $folder = public_path('storage/pelayanan');

            // Hapus gambar lama jika ada
            if ($pelayanan->gambar) {
                $oldFile = $folder . DIRECTORY_SEPARATOR . $pelayanan->gambar;
                if (file_exists($oldFile)) {
                    unlink($oldFile);
                }
            }

            // Upload gambar baru
            $file = $request->file('gambar');
            $namaGambar = time() . '_' . $file->getClientOriginalName();

            if (!file_exists($folder)) {
                mkdir($folder, 0755, true);
            }

            $file->move($folder, $namaGambar);
            $pelayanan->gambar = $namaGambar;
        }

        $pelayanan->update([
            'nama_pelayanan'  => $request->nama_pelayanan ?? $pelayanan->nama_pelayanan,
            'deskripsi'       => $request->deskripsi ?? $pelayanan->deskripsi,
            'harga'           => $request->harga ?? $pelayanan->harga,
            'durasi'          => $request->durasi ?? $pelayanan->durasi,
            'status_pelayanan'=> $request->status_pelayanan ?? $pelayanan->status_pelayanan,
            'gambar'          => $pelayanan->gambar,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pelayanan berhasil diupdate',
            'data'    => $pelayanan
        ]);
    }

    // Hapus pelayanan
    public function destroy($id)
    {
        $pelayanan = Pelayanan::find($id);

        if (!$pelayanan) {
            return response()->json([
                'success' => false,
                'message' => 'Pelayanan tidak ditemukan'
            ], 404);
        }

        if ($pelayanan->gambar) {
            $oldFile = public_path('storage/pelayanan') . DIRECTORY_SEPARATOR . $pelayanan->gambar;
            if (file_exists($oldFile)) {
                unlink($oldFile);
            }
        }

        $pelayanan->delete();

        return response()->json([
            'success' => true,
            'message' => 'Pelayanan berhasil dihapus'
        ]);
    }
}