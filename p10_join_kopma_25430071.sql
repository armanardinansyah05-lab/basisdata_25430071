-- =================================================================
-- Berkas: p10_join_kopma_25430071.sql
-- Penyusun: Arman Ardinansyah (NPM: 25430071)
-- Deskripsi: Skrip Kueri JOIN Modul 10 Proyek Terpandu (kopma_071)
-- =================================================================

USE kopma_071;

-- Aktifkan mode ketat pengelompokan sesuai syarat modul
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- -----------------------------------------------------------------
-- D.1 INNER JOIN: Barang Terlaris Bulan Oktober (KI-02)
-- -----------------------------------------------------------------
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- -----------------------------------------------------------------
-- D.2 JOIN Tiga Tabel: Anggota Belanja Terbesar (KI-04)
-- -----------------------------------------------------------------
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p ON p.id_anggota = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- -----------------------------------------------------------------
-- D.3 LEFT JOIN: Barang yang Belum Pernah Terjual (Data Tanpa Pasangan)
-- -----------------------------------------------------------------
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- -----------------------------------------------------------------
-- D.4 Membuktikan Perkalian Kartesius vs JOIN dengan Syarat ON
-- -----------------------------------------------------------------
-- 1. Tanpa syarat ON (Perkalian Kartesius)
SELECT COUNT(*) AS jumlah_kartesius FROM penjualan, detail_penjualan;

-- 2. Dengan syarat ON yang benar
SELECT COUNT(*) AS jumlah_join_benar
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;

-- -----------------------------------------------------------------
-- E. Latihan dan Modifikasi
-- -----------------------------------------------------------------
-- E.1 Nota Oktober beserta nama kasir dan nama anggota (pembeli umum = 'Umum')
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       pt.nama_petugas AS kasir,
       IFNULL(a.nama_anggota, 'Umum') AS pembeli
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01';

-- E.2 Bukti AB-04: Harga satuan di nota Pulpen Gel 0.5 vs harga master saat ini
SELECT p.no_nota_penjualan, p.tgl_penjualan, b.nama_barang,
       d.harga_satuan_detail_penjualan AS harga_saat_transaksi,
       b.harga_jual_barang AS harga_master_sekarang
FROM penjualan p
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
WHERE b.nama_barang = 'Pulpen Gel 0.5'
ORDER BY p.tgl_penjualan ASC;