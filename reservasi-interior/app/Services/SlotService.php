<?php

namespace App\Services;

use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * Aturan slot bengkel:
 * - Hari biasa: tiap slot menampung `kapasitas` pesanan (default 1).
 * - Fullset: 3 hari kerja (Minggu dilewati), mengunci slot yang dipilih di hari 1.
 *   Contoh: mulai Jumat => Jumat, Sabtu, Senin (selesai Senin).
 * - Hari yang dilewati Fullset: pesanan non-Fullset maksimal 1 per hari (slot mana pun).
 * - Fullset tidak boleh tumpang tindih dengan Fullset lain.
 * - Fullset ditolak jika SALAH SATU dari 3 hari kerjanya (termasuk hari ke-1)
 *   sudah punya 2 pesanan non-Fullset aktif atau lebih.
 * - Hanya pesanan aktif (status != Batal) yang dihitung.
 */
class SlotService
{
    const HARI_FULLSET = 3;
    const MAX_LAIN_SAAT_FULLSET = 1;
    const BATAS_TOLAK_FULLSET = 2; // pesanan non-Fullset aktif >= ini => Fullset ditolak

    public static function isFullsetName($nama): bool
    {
        return stripos((string) $nama, 'fullset') !== false;
    }

    public static function isFullsetId($idPelayanan): bool
    {
        $nama = DB::table('pelayanan')->where('id_pelayanan', $idPelayanan)->value('nama_pelayanan');
        return self::isFullsetName($nama);
    }

    /** Daftar tanggal kerja (Y-m-d) mulai dari $start, melewati Minggu. */
    public static function workingDays(string $start, int $n = self::HARI_FULLSET): array
    {
        $days = [];
        $d = Carbon::parse($start)->startOfDay();
        while (count($days) < $n) {
            if (!$d->isSunday()) {
                $days[] = $d->toDateString();
            }
            $d->addDay();
        }
        return $days;
    }

    // BARU: $exclude = id_pemesanan yang diabaikan (dipakai saat reschedule)
    private static function activeBookings(?string $exclude = null)
    {
        $q = DB::table('pemesanan as p')
            ->join('jadwal as j', 'j.id_jadwal', '=', 'p.id_jadwal')
            ->leftJoin('pelayanan as y', 'y.id_pelayanan', '=', 'p.id_pelayanan')
            ->where('p.status_pemesanan', '!=', 'Batal');

        if ($exclude) {
            $q->where('p.id_pemesanan', '!=', $exclude);
        }

        return $q->select('p.id_jadwal', 'j.tanggal', 'y.nama_pelayanan')->get();
    }

    /**
     * Hitung ketersediaan setiap jadwal.
     * @param iterable $jadwalList koleksi model Jadwal
     * @param bool $forFullset true jika pelanggan memilih layanan Fullset
     * @param string|null $excludePemesanan id_pemesanan yang tidak ikut dihitung (reschedule)
     * @return array id_jadwal => ['tersedia' => bool, 'alasan' => ?string, 'terpakai' => int, 'info' => ?string]
     */
    public static function evaluate($jadwalList, bool $forFullset, ?string $excludePemesanan = null): array
    {
        $occupied = []; // id_jadwal => jumlah pesanan aktif
        $others   = []; // tanggal => jumlah pesanan non-Fullset aktif
        $cover    = []; // tanggal => hari ke-berapa pengerjaan Fullset (1..3)

        foreach (self::activeBookings($excludePemesanan) as $b) {
            $tgl = Carbon::parse($b->tanggal)->toDateString();
            $occupied[$b->id_jadwal] = ($occupied[$b->id_jadwal] ?? 0) + 1;

            if (self::isFullsetName($b->nama_pelayanan)) {
                foreach (self::workingDays($tgl) as $i => $d) {
                    $cover[$d] = $i + 1;
                }
            } else {
                $others[$tgl] = ($others[$tgl] ?? 0) + 1;
            }
        }

        $hasil = [];
        foreach ($jadwalList as $j) {
            $tgl      = Carbon::parse($j->tanggal)->toDateString();
            $terpakai = $occupied[$j->id_jadwal] ?? 0;
            $alasan   = null;

            if (Carbon::parse($tgl)->isSunday()) {
                $alasan = 'Hari Minggu libur';
            } elseif ($terpakai >= (int) $j->kapasitas) {
                $alasan = 'Slot sudah terisi';
            } elseif (!$forFullset) {
                if (isset($cover[$tgl]) && ($others[$tgl] ?? 0) >= self::MAX_LAIN_SAAT_FULLSET) {
                    $alasan = 'Bengkel sedang mengerjakan Fullset, kuota hari ini habis';
                }
            } else {
                foreach (self::workingDays($tgl) as $i => $d) {
                    if (isset($cover[$d])) {
                        $alasan = 'Bentrok dengan pengerjaan Fullset lain';
                        break;
                    }
                    // SEMUA hari pengerjaan (hari ke-1, 2, 3): tolak jika sudah ada
                    // 2 pesanan biasa aktif atau lebih
                    if (($others[$d] ?? 0) >= self::BATAS_TOLAK_FULLSET) {
                        $alasan = $i === 0
                            ? 'Hari pertama pengerjaan sudah ada ' . self::BATAS_TOLAK_FULLSET . ' pesanan lain'
                            : 'Hari ke-' . ($i + 1) . ' pengerjaan sudah penuh';
                        break;
                    }
                }
            }

            // Info hari pengerjaan Fullset (selalu muncul walau kuota belum habis)
            $info = null;
            if (isset($cover[$tgl])) {
                $sisa = max(0, self::MAX_LAIN_SAAT_FULLSET - ($others[$tgl] ?? 0));
                $info = 'Hari ke-' . $cover[$tgl] . ' dari ' . self::HARI_FULLSET
                      . ' pengerjaan Fullset. Sisa kuota pesanan lain hari ini: ' . $sisa;
            }

            $hasil[$j->id_jadwal] = [
                'tersedia' => $alasan === null,
                'alasan'   => $alasan,
                'terpakai' => $terpakai,
                'info'     => $info,
            ];
        }

        return $hasil;
    }

    /** Cek satu jadwal. */
    public static function cek($jadwal, bool $forFullset, ?string $excludePemesanan = null): array
    {
        return self::evaluate([$jadwal], $forFullset, $excludePemesanan)[$jadwal->id_jadwal];
    }
}