-- =================================================================
-- Berkas: p10_join_25430071.sql
-- Penyusun: Arman Ardinansyah (NPM: 25430071)
-- Deskripsi: Skrip Kueri Relasional (JOIN) Proyek Mandiri (toko_071)
-- =================================================================

USE toko_071;

SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- [KI-01] INNER JOIN 2 Tabel: Laporan Omzet per Invoice Pesanan
-- Jalur ERD: pesanan -> detail_pesanan
-- Pertanyaan: Berapa total nilai transaksi (omzet) untuk setiap nomor invoice pesanan?
SELECT p.no_invoice, DATE_FORMAT(p.tgl_pesanan, '%d-%m-%Y') AS tanggal,
       SUM(dp.qty_detail_pesanan * dp.harga_satuan_detail_pesanan) AS total_omzet
FROM pesanan p
INNER JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
GROUP BY p.id_pesanan, p.no_invoice, p.tgl_pesanan
ORDER BY p.tgl_pesanan ASC;

-- [KI-02] INNER JOIN 2 Tabel + Agregasi: Produk Terlaris Berdasarkan Kuantitas Terjual
-- Jalur ERD: produk -> detail_pesanan
-- Pertanyaan: Produk apa saja yang paling banyak terjual di toko daring?
SELECT pr.kode_produk, pr.nama_produk, pr.kategori_produk,
       SUM(dp.qty_detail_pesanan) AS total_unit_terjual
FROM produk pr
INNER JOIN detail_pesanan dp ON dp.id_produk = pr.id_produk
GROUP BY pr.id_produk, pr.kode_produk, pr.nama_produk, pr.kategori_produk
ORDER BY total_unit_terjual DESC
LIMIT 5;

-- [KI-04] INNER JOIN 3 Tabel: Rekapitulasi Akumulasi Belanja per Pelanggan
-- Jalur ERD: pelanggan -> pesanan -> detail_pesanan
-- Pertanyaan: Siapa saja pelanggan yang telah bertransaksi beserta total belanja dan jumlah invoicenya?
SELECT pl.id_pelanggan, pl.nama_pelanggan,
       COUNT(DISTINCT p.id_pesanan) AS jumlah_pesanan,
       SUM(dp.qty_detail_pesanan * dp.harga_satuan_detail_pesanan) AS total_belanja
FROM pelanggan pl
INNER JOIN pesanan p ON p.id_pelanggan = pl.id_pelanggan
INNER JOIN detail_pesanan dp ON dp.id_pesanan = p.id_pesanan
GROUP BY pl.id_pelanggan, pl.nama_pelanggan
ORDER BY total_belanja DESC;

-- [KI-04b] LEFT JOIN (Kasus Data Tanpa Pasangan): Daftar Pelanggan yang Belum Pernah Memesan
-- Jalur ERD: pelanggan -> pesanan
-- Pertanyaan: Siapa saja pelanggan terdaftar yang belum pernah melakukan transaksi pesanan sama sekali?
SELECT pl.id_pelanggan, pl.nama_pelanggan, pl.email_pelanggan,
       COUNT(p.id_pesanan) AS jumlah_pesanan
FROM pelanggan pl
LEFT JOIN pesanan p ON p.id_pelanggan = pl.id_pelanggan
GROUP BY pl.id_pelanggan, pl.nama_pelanggan, pl.email_pelanggan
HAVING COUNT(p.id_pesanan) = 0;

-- [KI-05] INNER JOIN 4 Tabel: Rincian Lengkap Pengiriman Kurir dan Status Pembayaran
-- Jalur ERD: pelanggan -> pesanan -> kurir & pesanan -> pembayaran
-- Pertanyaan: Bagaimana rincian pengiriman pesanan tiap pelanggan beserta kurir dan status pembayarannya?
SELECT p.no_invoice, pl.nama_pelanggan, k.nama_kurir, k.layanan_kurir,
       pb.metode_pembayaran, pb.status_pembayaran
FROM pesanan p
INNER JOIN pelanggan pl ON pl.id_pelanggan = p.id_pelanggan
INNER JOIN kurir k ON k.id_kurir = p.id_kurir
INNER JOIN pembayaran pb ON pb.id_pesanan = p.id_pesanan
ORDER BY p.tgl_pesanan ASC;