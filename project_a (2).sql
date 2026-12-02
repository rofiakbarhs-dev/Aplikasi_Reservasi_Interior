-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 01, 2026 at 10:27 AM
-- Server version: 10.11.16-MariaDB
-- PHP Version: 8.3.36

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `project_a`
--

-- --------------------------------------------------------

--
-- Table structure for table `admin`
--

CREATE TABLE `admin` (
  `id_admin` varchar(10) NOT NULL,
  `nama_admin` varchar(50) NOT NULL,
  `email` varchar(75) NOT NULL,
  `username` varchar(30) NOT NULL,
  `password` varchar(255) NOT NULL,
  `no_telp` varchar(15) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `admin`
--

INSERT INTO `admin` (`id_admin`, `nama_admin`, `email`, `username`, `password`, `no_telp`) VALUES
('ADM000', 'admin', 'admin@gmail.com', 'admin', '0192023a7bbd73250516f069df18b500', '082177367637');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) NOT NULL,
  `value` mediumtext NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `expiration` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `connection` text NOT NULL,
  `queue` text NOT NULL,
  `payload` longtext NOT NULL,
  `exception` longtext NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `jadwal`
--

CREATE TABLE `jadwal` (
  `id_jadwal` varchar(10) NOT NULL,
  `waktu` time NOT NULL,
  `tanggal` date NOT NULL,
  `kapasitas` int(2) NOT NULL,
  `status_jadwal` enum('Tersedia','Penuh') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `jadwal`
--

INSERT INTO `jadwal` (`id_jadwal`, `waktu`, `tanggal`, `kapasitas`, `status_jadwal`) VALUES
('JM22052609', '09:00:00', '2026-05-22', 1, 'Penuh'),
('JM22052612', '12:00:00', '2026-05-22', 1, 'Penuh'),
('JM22052615', '15:00:00', '2026-05-22', 1, 'Tersedia'),
('JM26062613', '13:00:00', '2026-06-26', 1, 'Tersedia'),
('KM21052609', '09:00:00', '2026-05-21', 1, 'Penuh'),
('KM21052612', '12:00:00', '2026-05-21', 1, 'Penuh'),
('KM21052615', '15:00:00', '2026-05-21', 1, 'Penuh'),
('KM25062612', '12:00:00', '2026-06-25', 1, 'Penuh'),
('RB02122608', '08:30:00', '2026-12-02', 1, 'Penuh'),
('RB02122612', '12:30:00', '2026-12-02', 1, 'Penuh'),
('RB02122615', '15:00:00', '2026-12-02', 1, 'Penuh'),
('RB20052609', '09:00:00', '2026-05-20', 3, 'Tersedia'),
('RB20052615', '15:00:00', '2026-05-20', 1, 'Penuh'),
('RB24062609', '09:00:00', '2026-06-24', 1, 'Penuh'),
('RB25112610', '10:00:00', '2026-11-25', 2, 'Tersedia'),
('SL01122608', '08:30:00', '2026-12-01', 1, 'Penuh'),
('SL01122612', '12:30:00', '2026-12-01', 1, 'Penuh'),
('SL01122615', '15:00:00', '2026-12-01', 1, 'Penuh'),
('SL19052609', '09:00:00', '2026-05-19', 1, 'Penuh'),
('SL19052610', '10:00:00', '2026-05-19', 1, 'Penuh'),
('SL24112617', '17:00:00', '2026-11-24', 3, 'Tersedia'),
('SN18052608', '08:00:00', '2026-05-18', 1, 'Tersedia'),
('SN18052609', '09:00:00', '2026-05-18', 1, 'Tersedia'),
('SN18052621', '21:00:00', '2026-05-18', 1, 'Tersedia'),
('SN29062612', '12:00:00', '2026-06-29', 1, 'Tersedia'),
('SN30112608', '08:30:00', '2026-11-30', 1, 'Tersedia'),
('SN30112612', '12:30:00', '2026-11-30', 1, 'Tersedia'),
('SN30112615', '15:00:00', '2026-11-30', 1, 'Tersedia'),
('ST27062608', '08:00:00', '2026-06-27', 1, 'Tersedia');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `queue` varchar(255) NOT NULL,
  `payload` longtext NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL,
  `reserved_at` int(10) UNSIGNED DEFAULT NULL,
  `available_at` int(10) UNSIGNED NOT NULL,
  `created_at` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `total_jobs` int(11) NOT NULL,
  `pending_jobs` int(11) NOT NULL,
  `failed_jobs` int(11) NOT NULL,
  `failed_job_ids` longtext NOT NULL,
  `options` mediumtext DEFAULT NULL,
  `cancelled_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  `finished_at` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1);

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `pelanggan`
--

CREATE TABLE `pelanggan` (
  `id_pelanggan` varchar(10) NOT NULL,
  `nama` varchar(50) NOT NULL,
  `email` varchar(75) NOT NULL,
  `alamat` text NOT NULL,
  `username` varchar(30) NOT NULL,
  `password` varchar(255) NOT NULL,
  `no_hp` varchar(15) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pelanggan`
--

INSERT INTO `pelanggan` (`id_pelanggan`, `nama`, `email`, `alamat`, `username`, `password`, `no_hp`) VALUES
('AD062604', 'adika', 'adika@gmail.com', 'VGH', 'adika123', '$2y$12$.baWyhi72jpNQATeiFzT4eQPAxkDqg7Ux29sLcie82IrECc3x1hFO', '082635378'),
('FA052603', 'Faathir', 'faathir@gmail.com', 'Babelan Polsek', 'faathir123', '$2y$12$xV2UT3KbL6NzM9hXWdBBOeJTLNS.cadzZFHgMOwxgcpAOxZEKUysK', '0831371371'),
('GE052601', 'Genta Dzaky', 'gentapargoy@gmail.com', 'Vip', 'genta123', '$2y$12$NViOAu0U/HTaEPMjn0386uyrdsSkVducaLKIda4lsnArm5IsI.yAe', '0826271617'),
('RO052602', 'Rofi Akbar', 'rofipargoy@gmail.com', 'bojong kenyot', 'rofi123', '$2y$12$s3nLgJeMsfwX/EziY9zuT.T9ZLJQvyN0ppnRYaTGLI4QUaEkz0Nb.', '08231631363');

-- --------------------------------------------------------

--
-- Table structure for table `pelayanan`
--

CREATE TABLE `pelayanan` (
  `id_pelayanan` varchar(10) NOT NULL,
  `nama_pelayanan` varchar(100) NOT NULL,
  `deskripsi` text NOT NULL,
  `harga` decimal(10,2) NOT NULL,
  `durasi` int(11) NOT NULL,
  `status_pelayanan` enum('Aktif','Nonaktif') NOT NULL,
  `gambar` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pelayanan`
--

INSERT INTO `pelayanan` (`id_pelayanan`, `nama_pelayanan`, `deskripsi`, `harga`, `durasi`, `status_pelayanan`, `gambar`) VALUES
('PLPM001', 'Jok Mobil', 'Memodifikasi Dan memperbaiki jok dengan bahan kulit asli, semi kulit, sistetis(mbtech,leatherluxe,forche)', 500000.00, 10, 'Aktif', '1779097741_scaled_jok mbil.jpg'),
('PLPM002', 'Karpet Dasar', 'Memodifikasi dan Memperbaiki dengan bahan kulit asli, semi kulit, sistetis(mbtech,leatherluxe,forche)', 500000.00, 10, 'Aktif', '1779097788_scaled_karpet dasar.jpg'),
('PLPM003', 'Plafon', 'Memodifikasi dan memperbaiki dengan bahan kulit asli, semi kulit, sistetis(mbtech,leatherluxe,forche)', 500000.00, 10, 'Aktif', '1779097875_scaled_plafon mobil.jpg'),
('PLPM004', 'Pintu', 'Memodifikasi dan Memperbaiki dengan bahan kulit asli, semi kulit, sistetis(mbtech,leatherluxe,forche)', 500000.00, 10, 'Aktif', '1779097933_scaled_pintu.jpg'),
('PLPM005', 'Dashboard', 'Modifikasi dan Memperbaiki dengan bahan kulit asli, semi kulit, sistetis(mbtech,leatherluxe,forche)', 500000.00, 10, 'Aktif', '1779097980_scaled_dahsboard mobil.jpg'),
('PLPM006', 'Perbaikan Fullset Pemasangan', 'Semua perbaikan dalam 1 paket: jok, karpet dasar, plafon, pintu, dan dashboard, termasuk pemasangan', 2500000.00, 72, 'Aktif', '1779097741_scaled_jok mbil.jpg');

-- --------------------------------------------------------

--
-- Table structure for table `pembayaran`
--

CREATE TABLE `pembayaran` (
  `id_pembayaran` varchar(10) NOT NULL,
  `tanggal_pembayaran` datetime NOT NULL,
  `total_bayar` decimal(10,2) NOT NULL,
  `status_pembayaran` enum('Lunas','Belum Lunas') NOT NULL,
  `bukti_pembayaran` varchar(255) NOT NULL,
  `id_pemesanan` varchar(10) NOT NULL,
  `metode_pembayaran` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pembayaran`
--

INSERT INTO `pembayaran` (`id_pembayaran`, `tanggal_pembayaran`, `total_bayar`, `status_pembayaran`, `bukti_pembayaran`, `id_pemesanan`, `metode_pembayaran`) VALUES
('B011226001', '2026-12-01 09:11:54', 2500000.00, 'Lunas', 'bukti_1796116311508.jpg', 'PS1226013', 'Bank Transfer'),
('B170526001', '2026-05-17 07:16:09', 500000.00, 'Lunas', 'bukti_1779002166647.jpg', 'PS0526001', 'Bank Transfer'),
('B180526002', '2026-05-18 09:58:24', 500000.00, 'Lunas', 'bukti_1779098294193.jpg', 'PS0526002', 'Bank Transfer'),
('B180526003', '2026-05-18 13:47:16', 500000.00, 'Lunas', 'bukti_1779112032616.jpg', 'PS0526003', 'Bank Transfer'),
('B180526005', '2026-05-18 18:12:29', 500000.00, 'Lunas', 'cash_payment', 'PS0526005', 'Cash on Service'),
('B190526006', '2026-05-19 09:27:03', 500000.00, 'Lunas', 'bukti_1779182555958.jpg', 'PS0526007', 'Bank Transfer'),
('B190526007', '2026-05-19 12:32:21', 500000.00, 'Lunas', 'cash_payment', 'PS0526008', 'Cash on Service'),
('B190526008', '2026-05-19 13:49:23', 500000.00, 'Lunas', 'cash_payment', 'PS0526009', 'Cash on Service'),
('B190526009', '2026-05-19 14:16:23', 500000.00, 'Lunas', 'bukti_1779200180642.jpg', 'PS0526004', 'Bank Transfer'),
('B190526010', '2026-05-19 15:11:06', 500000.00, 'Lunas', 'bukti_1779203462962.jpg', 'PS0526010', 'Bank Transfer'),
('B240626001', '2026-06-24 04:23:58', 500000.00, 'Lunas', 'bukti_1782275032758.jpg', 'PS0626011', 'Bank Transfer'),
('B240626002', '2026-06-24 04:45:57', 500000.00, 'Lunas', 'cash_payment', 'PS0626012', 'Cash on Service'),
('B240626003', '2026-06-24 04:46:30', 500000.00, 'Lunas', 'bukti_1782276386370.jpg', 'PS0626012', 'Bank Transfer');

-- --------------------------------------------------------

--
-- Table structure for table `pemesanan`
--

CREATE TABLE `pemesanan` (
  `id_pemesanan` varchar(10) NOT NULL,
  `tanggal_pemesanan` datetime NOT NULL,
  `status_pemesanan` enum('Pending','Konfirmasi','Batal','Proses','Selesai') NOT NULL,
  `catatan` text NOT NULL,
  `id_pelanggan` varchar(10) NOT NULL,
  `id_jadwal` varchar(10) NOT NULL,
  `id_pelayanan` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pemesanan`
--

INSERT INTO `pemesanan` (`id_pemesanan`, `tanggal_pemesanan`, `status_pemesanan`, `catatan`, `id_pelanggan`, `id_jadwal`, `id_pelayanan`) VALUES
('PS0526001', '2026-05-17 07:15:42', 'Selesai', 'mau kulit dari filipina', 'GE052601', 'SN18052608', 'PLPM001'),
('PS0526002', '2026-05-18 09:57:53', 'Selesai', 'aku mau bahan kulit asli', 'RO052602', 'SL19052610', 'PLPM001'),
('PS0526003', '2026-05-18 13:46:58', 'Selesai', 'mau kulit sintetis mbtech', 'GE052601', 'RB20052615', 'PLPM003'),
('PS0526004', '2026-05-18 16:35:42', 'Selesai', 'pengen semi kulit', 'RO052602', 'KM21052612', 'PLPM004'),
('PS0526005', '2026-05-18 18:11:27', 'Selesai', 'sintetis forche merk mobil pajero', 'RO052602', 'SL19052609', 'PLPM002'),
('PS0526006', '2026-05-19 08:35:52', 'Batal', 'bhan sintetis dan merk mobil avanza', 'GE052601', 'JM22052609', 'PLPM005'),
('PS0526007', '2026-05-19 09:11:10', 'Selesai', 'bahan sintetis mbtech merk mobil avanza jeep', 'GE052601', 'KM21052609', 'PLPM003'),
('PS0526008', '2026-05-19 12:32:04', 'Selesai', 'kulit Asli Merk mobil LAMBORGINI TERUTUTUTUTU', 'FA052603', 'KM21052615', 'PLPM002'),
('PS0526009', '2026-05-19 13:41:16', 'Selesai', 'Mobil Pajero Kulit Asli', 'RO052602', 'RB20052609', 'PLPM005'),
('PS0526010', '2026-05-19 15:10:30', 'Selesai', 'Mobil Supra Kulit asli', 'RO052602', 'JM22052612', 'PLPM001'),
('PS0626011', '2026-06-24 04:23:47', 'Selesai', 'merk pajero bahan nya kulit asli', 'RO052602', 'KM25062612', 'PLPM003'),
('PS0626012', '2026-06-24 04:45:45', 'Selesai', 'Merk pajero bahan kulit asli', 'AD062604', 'RB24062609', 'PLPM001'),
('PS1226013', '2026-12-01 09:11:38', 'Proses', 'pajero', 'RO052602', 'SL01122612', 'PLPM006');

-- --------------------------------------------------------

--
-- Table structure for table `reschedule`
--

CREATE TABLE `reschedule` (
  `id_reschedule` varchar(10) NOT NULL,
  `tanggal_pengajuan` date NOT NULL,
  `alasan` text NOT NULL,
  `status_reschedule` enum('Disetujui','Ditolak','Pending') NOT NULL,
  `id_pemesanan` varchar(10) NOT NULL,
  `id_jadwal` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `reschedule`
--

INSERT INTO `reschedule` (`id_reschedule`, `tanggal_pengajuan`, `alasan`, `status_reschedule`, `id_pemesanan`, `id_jadwal`) VALUES
('R180526001', '2026-05-18', 'besok ada acara di undang sama The lisan al ghaib buat slametan anak nya yang baru lahir ke planet arakis', 'Disetujui', 'PS0526001', 'SN18052608'),
('R180526002', '2026-05-18', 'Aku mau mandi', 'Ditolak', 'PS0526002', 'RB20052609'),
('R180526003', '2026-05-18', 'lupa ada anak kucing mau lahiran', 'Ditolak', 'PS0526003', 'KM21052612'),
('R240626004', '2026-06-24', 'sibuk', 'Pending', 'PS0626012', 'SN29062612');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) NOT NULL,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` longtext NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `sessions`
--

INSERT INTO `sessions` (`id`, `user_id`, `ip_address`, `user_agent`, `payload`, `last_activity`) VALUES
('9I1GMbbjhX7AEBljnN2WcCyU7cCMFneFSHkvvJw4', NULL, '127.0.0.1', 'PostmanRuntime/7.54.0', 'YTozOntzOjY6Il90b2tlbiI7czo0MDoiRFBmVnZ5WU5BeW9WcGNwbGp2UldWNUNCd2p0c1hqaG44RWxkSnZOTyI7czo5OiJfcHJldmlvdXMiO2E6Mjp7czozOiJ1cmwiO3M6MjE6Imh0dHA6Ly8xMjcuMC4wLjE6ODAwMCI7czo1OiJyb3V0ZSI7Tjt9czo2OiJfZmxhc2giO2E6Mjp7czozOiJvbGQiO2E6MDp7fXM6MzoibmV3IjthOjA6e319fQ==', 1778682198);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) NOT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admin`
--
ALTER TABLE `admin`
  ADD PRIMARY KEY (`id_admin`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`);

--
-- Indexes for table `jadwal`
--
ALTER TABLE `jadwal`
  ADD PRIMARY KEY (`id_jadwal`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `pelanggan`
--
ALTER TABLE `pelanggan`
  ADD PRIMARY KEY (`id_pelanggan`);

--
-- Indexes for table `pelayanan`
--
ALTER TABLE `pelayanan`
  ADD PRIMARY KEY (`id_pelayanan`);

--
-- Indexes for table `pembayaran`
--
ALTER TABLE `pembayaran`
  ADD PRIMARY KEY (`id_pembayaran`),
  ADD KEY `id_pemesanan` (`id_pemesanan`);

--
-- Indexes for table `pemesanan`
--
ALTER TABLE `pemesanan`
  ADD PRIMARY KEY (`id_pemesanan`),
  ADD KEY `id_jadwal` (`id_jadwal`),
  ADD KEY `id_pelanggan` (`id_pelanggan`),
  ADD KEY `id_pelayanan` (`id_pelayanan`);

--
-- Indexes for table `reschedule`
--
ALTER TABLE `reschedule`
  ADD PRIMARY KEY (`id_reschedule`),
  ADD KEY `id_jadwal` (`id_jadwal`),
  ADD KEY `id_pemesanan` (`id_pemesanan`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `pembayaran`
--
ALTER TABLE `pembayaran`
  ADD CONSTRAINT `pembayaran_ibfk_1` FOREIGN KEY (`id_pemesanan`) REFERENCES `pemesanan` (`id_pemesanan`);

--
-- Constraints for table `pemesanan`
--
ALTER TABLE `pemesanan`
  ADD CONSTRAINT `pemesanan_ibfk_1` FOREIGN KEY (`id_jadwal`) REFERENCES `jadwal` (`id_jadwal`),
  ADD CONSTRAINT `pemesanan_ibfk_2` FOREIGN KEY (`id_pelanggan`) REFERENCES `pelanggan` (`id_pelanggan`),
  ADD CONSTRAINT `pemesanan_ibfk_3` FOREIGN KEY (`id_pelayanan`) REFERENCES `pelayanan` (`id_pelayanan`);

--
-- Constraints for table `reschedule`
--
ALTER TABLE `reschedule`
  ADD CONSTRAINT `reschedule_ibfk_1` FOREIGN KEY (`id_jadwal`) REFERENCES `jadwal` (`id_jadwal`),
  ADD CONSTRAINT `reschedule_ibfk_2` FOREIGN KEY (`id_pemesanan`) REFERENCES `pemesanan` (`id_pemesanan`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
