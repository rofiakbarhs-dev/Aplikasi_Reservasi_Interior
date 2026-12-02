<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Pelanggan extends Model
{
    protected $table = 'pelanggan';
    protected $primaryKey = 'id_pelanggan';
    public $incrementing = false;
    protected $keyType = 'string';

    public $timestamps = false;

    protected $fillable = [
        'id_pelanggan',
        'nama',
        'email',
        'alamat',
        'no_hp',
        'username',
        'password'
    ];

    protected $hidden = ['password'];
}