<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\Jadwal;

class Pemesanan extends Model
{
    protected $table = 'pemesanan';
    protected $primaryKey = 'id_pemesanan';
    public $incrementing = false;
    protected $keyType = 'string';
    public $timestamps = false;
 
    public function pembayaran()
    {
        return $this->hasOne(\App\Models\Pembayaran::class, 'id_pemesanan', 'id_pemesanan');
    }
    // Relasi ke jadwal
    public function jadwal()
    {
        return $this->belongsTo(Jadwal::class, 'id_jadwal', 'id_jadwal');
    }

    protected $fillable = [
        'id_pemesanan',
        'tanggal_pemesanan',
        'status_pemesanan',
        'catatan',
        'id_pelanggan',
        'id_jadwal',
        'id_pelayanan'
    ];
}