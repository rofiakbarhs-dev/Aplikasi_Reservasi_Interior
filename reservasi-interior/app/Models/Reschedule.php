<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use App\Models\Jadwal;
use App\Models\Pemesanan;

class Reschedule extends Model
{
    protected $table = 'reschedule';
    protected $primaryKey = 'id_reschedule';
    public $incrementing = false;
    protected $keyType = 'string';
    public $timestamps = false;

    // Relasi ke jadwal baru yang diajukan
    public function jadwal()
    {
        return $this->belongsTo(Jadwal::class, 'id_jadwal', 'id_jadwal');
    }

    // Relasi ke pemesanan
    public function pemesanan()
    {
        return $this->belongsTo(Pemesanan::class, 'id_pemesanan', 'id_pemesanan');
    }

    protected $fillable = [
        'id_reschedule',
        'tanggal_pengajuan',
        'alasan',
        'status_reschedule',
        'id_pemesanan',
        'id_jadwal'
    ];
}