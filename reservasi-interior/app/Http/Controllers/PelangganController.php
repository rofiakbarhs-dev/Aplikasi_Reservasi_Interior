<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Pelanggan;
use Illuminate\Support\Facades\Hash;

class PelangganController extends Controller
{
    // Ambil semua pelanggan
    public function index()
    {
        $pelanggan = Pelanggan::all();
        return response()->json([
            'success' => true,
            'data'    => $pelanggan
        ]);
    }

    // Ambil detail pelanggan
    public function show($id)
    {
        $pelanggan = Pelanggan::find($id);

        if (!$pelanggan) {
            return response()->json([
                'success' => false,
                'message' => 'Pelanggan tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data'    => $pelanggan
        ]);
    }

    // Update data pelanggan
    public function update(Request $request, $id)
    {
        $pelanggan = Pelanggan::find($id);

        if (!$pelanggan) {
            return response()->json([
                'success' => false,
                'message' => 'Pelanggan tidak ditemukan'
            ], 404);
        }

        $pelanggan->update([
            'nama'    => $request->nama ?? $pelanggan->nama,
            'email'   => $request->email ?? $pelanggan->email,
            'alamat'  => $request->alamat ?? $pelanggan->alamat,
            'no_hp' => $request->no_hp ?? $pelanggan->no_hp,
            'password'=> $request->password 
                         ? Hash::make($request->password) 
                         : $pelanggan->password,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Data pelanggan berhasil diupdate',
            'data'    => $pelanggan
        ]);
    }

    // Hapus pelanggan
    public function destroy($id)
    {
        $pelanggan = Pelanggan::find($id);

        if (!$pelanggan) {
            return response()->json([
                'success' => false,
                'message' => 'Pelanggan tidak ditemukan'
            ], 404);
        }

        $pelanggan->delete();

        return response()->json([
            'success' => true,
            'message' => 'Pelanggan berhasil dihapus'
        ]);
    }
}