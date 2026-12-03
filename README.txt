===================================================================
PANDUAN INSTALASI WEB INTERAKTIF 5 RASUL ULUL AZMI & ADMIN PANEL
===================================================================

1. SETUP DATABASE SUPABASE
   - Buka Dashboard Supabase Anda: https://pdfrdyvmcdowxwhsztte.supabase.co
   - Masuk ke menu "SQL Editor" -> "New query".
   - Salin seluruh isi file `setup_supabase.sql` dan klik "Run".
   - Otomatis akan terbuat 7 tabel lengkap beserta data awal 5 Rasul Ulul Azmi,
     identitas kelompok, soal kuis, garis waktu, dan katalog hadiah random.

2. AKSES HALAMAN UTAMA (index.html)
   - Menampilkan identitas kelompok, dosen pengampu, anggota kelompok, dan logo.
   - Fitur Gamifikasi:
     * Poin (+20 Poin setiap menyelesaikan materi Rasul, +25-30 Poin per soal kuis).
     * Level Otomatis (Setiap kelipatan 100 Poin naik 1 Level).
     * Peti Harta Karun Hadiah Random (Gacha 7 Artifak dari Common hingga Legendary).
   - Fitur Materi Multi-Usia & Audio Storytelling:
     * Tab "Versi Mudah (Anak & Keluarga)" dan "Versi Lengkap (Remaja & Dewasa)".
     * Pemutar Suara Cerita Audio Bahasa Indonesia otomatis untuk setiap Rasul.

3. AKSES HALAMAN ADMIN (admin.html)
   - Login menggunakan email: owner@sejarahislam.id dan password akun Supabase Anda.
   - Bisa mengubah seluruh teks halaman, logo (URL/upload), nama kelompok,
     dosen pengampu, tambah/ubah/hapus anggota kelompok (NIM & peran),
     tambah/ubah/hapus materi Rasul & naskah audio, garis waktu, kuis, dan hadiah.
