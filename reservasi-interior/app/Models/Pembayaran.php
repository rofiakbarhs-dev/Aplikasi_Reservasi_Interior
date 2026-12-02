<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pembayaran extends Model
{
    protected $table = 'pembayaran';
    protected $primaryKey = 'id_pembayaran';
    public $incrementing = false;
    protected $keyType = 'string';

    public $timestamps = false;

    protected $fillable = [
        'id_pembayaran',
        'tanggal_pembayaran',
        'total_bayar',
        'status_pembayaran',
        'bukti_pembayaran',
        'id_pemesanan',
        'metode_pembayaran',
    ];
}