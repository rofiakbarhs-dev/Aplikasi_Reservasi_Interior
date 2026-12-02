<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use App\Models\Pelanggan;
use App\Models\Admin;
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    // Register Pelanggan
    public function register(Request $request)
    {
        $request->validate([
            'nama'     => 'required',
            'email'    => 'required|email|unique:pelanggan',
            'username' => 'required|unique:pelanggan',
            'password' => 'required|min:6',
            'alamat'   => 'required',
        ]);

        // Generate ID Pelanggan otomatis
        $bulan = date('m');
        $tahun = date('y');
        $count = Pelanggan::count() + 1;
        $nomor = str_pad($count, 2, '0', STR_PAD_LEFT);
        $inisial = strtoupper(substr($request->nama, 0, 2));
        $id = $inisial . $bulan . $tahun . $nomor;

        $pelanggan = Pelanggan::create([
            'id_pelanggan' => $id,
            'nama'         => $request->nama,
            'email'        => $request->email,
            'username'     => $request->username,
            'password'     => Hash::make($request->password),
            'alamat'       => $request->alamat,
            'no_hp' => $request->no_hp,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Registrasi berhasil',
            'data'    => $pelanggan
        ], 201);
    }

    // Login Pelanggan
    public function loginPelanggan(Request $request)
    {
        $request->validate([
            'username' => 'required',
            'password' => 'required',
        ]);

        $pelanggan = Pelanggan::where('username', $request->username)->first();

        if (!$pelanggan || !Hash::check($request->password, $pelanggan->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Username atau password salah'
            ], 401);
        }

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil',
            'data'    => $pelanggan
        ]);
    }

    // Login Admin
    // Login Admin
    // Login Admin (Versi Final & Stabil)
    public function loginAdmin(Request $request)
    {
        $request->validate([
            'username' => 'required',
            'password' => 'required',
        ]);

        // 1. Cari data admin berdasarkan username murni menggunakan Query Builder
        $admin = \DB::table('admin')->where('username', $request->username)->first();

        // 2. Jika username tidak ditemukan
        if (!$admin) {
            return response()->json([
                'success' => false,
                'message' => 'Username atau password salah'
            ], 401);
        }

        // 3. COCOKKAN PASSWORD MENGGUNAKAN MD5
        // Ini jalan pintas paling aman supaya tidak didepak oleh error Hash::check
        if (md5($request->password) !== $admin->password) {
            return response()->json([
                'success' => false,
                'message' => 'Username atau password salah'
            ], 401);
        }

        // 4. Jika sukses, kirim response payload yang dinantikan oleh Flutter
        return response()->json([
            'success' => true,
            'message' => 'Login admin berhasil',
            'data'    => [
                'id_admin'   => $admin->id_admin,
                'nama'       => $admin->nama_admin, // Disamakan menjadi 'nama' sesuai target SessionService Flutter
                'email'      => $admin->email,
                'username'   => $admin->username,
                'no_telp'    => $admin->no_telp,
            ]
        ]);
    }
}