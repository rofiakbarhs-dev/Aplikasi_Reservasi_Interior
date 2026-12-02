<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pelayanan extends Model
{
    protected $table = 'pelayanan';
    protected $primaryKey = 'id_pelayanan';
    public $incrementing = false;
    protected $keyType = 'string';

    public $timestamps = false;

    protected $fillable = [
        'id_pelayanan',
        'nama_pelayanan',
        'deskripsi',
        'harga',
        'durasi',
        'status_pelayanan',
        'gambar',
    ];
}