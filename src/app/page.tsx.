# MUTABA'AH — Website absensi & perkembangan murid

Website Next.js responsif untuk guru dan orang tua. Ini adalah proyek website (bukan APK).

## Yang tersedia
- Halaman awal dan antarmuka login guru / akses orang tua.
- Dashboard guru, data murid (tambah/edit/hapus), absensi harian dengan upsert unik per murid/tanggal.
- Rekap bulanan otomatis dan ekspor CSV.
- Progress 5 level dengan pembaruan manual oleh guru.
- Catatan perkembangan dan pesan untuk orang tua.
- Dashboard orang tua terpisah pada tampilan aplikasi.
- Skema Supabase dan kebijakan RLS awal.

## Mode pratinjau
Tanpa kredensial Supabase, aplikasi berjalan dengan data contoh di `localStorage` browser. Data mode ini hanya tersimpan di browser/perangkat tersebut, belum tersinkronisasi online. Login online dan akses lintas perangkat memerlukan Supabase.

## Menjalankan di komputer
1. Instal Node.js versi 20 atau lebih baru.
2. Ekstrak proyek, buka terminal di folder proyek.
3. Jalankan `npm install`.
4. Salin `.env.example` menjadi `.env.local`.
5. Untuk pratinjau, biarkan env kosong; jalankan `npm run dev` lalu buka `http://localhost:3000`.

## Mengaktifkan database online (gratis selama kuota Free mencukupi)
1. Buat proyek di https://supabase.com/dashboard.
2. Buka SQL Editor, jalankan seluruh isi `supabase/schema.sql`.
3. Buat user guru melalui Authentication → Users, lalu buat baris `profiles` dengan `id` sama dan `role='teacher'`.
4. Untuk orang tua: buat user Auth masing-masing, buat profile `role='parent'`, lalu buat relasi `parent_students` ke murid yang benar.
5. Salin Project URL dan anon/public key dari Project Settings → API ke `.env.local`:
   `NEXT_PUBLIC_SUPABASE_URL=...`
   `NEXT_PUBLIC_SUPABASE_ANON_KEY=...`
6. Jalankan ulang server. Untuk Vercel, masukkan dua variabel yang sama pada Project → Settings → Environment Variables.

## Deploy ke URL publik via Vercel
1. Push folder proyek ini ke repository GitHub.
2. Login ke https://vercel.com dengan GitHub, pilih Add New → Project, import repository.
3. Tambahkan dua environment variables Supabase di pengaturan project.
4. Klik Deploy. Vercel akan memberi URL `*.vercel.app` yang bisa dibuka di Chrome, Safari, dan browser lain.

## Catatan keamanan dan status implementasi
- Frontend sudah menggunakan Supabase client dengan anon key; jangan pernah memasukkan `service_role` key ke browser.
- RLS harus diaktifkan (sudah pada schema) dan policy perlu diuji dengan akun guru/orang tua sebelum dipakai dengan data anak sungguhan.
- Pembuatan akun dan relasi parent_students dilakukan melalui dashboard Supabase oleh administrator. Form pengelolaan akun orang tua dan reset password mandiri belum diselesaikan pada versi awal ini.
- Kode akses satu kali / kode orang tua belum menjadi mekanisme login produksi; untuk produksi gunakan email + password Auth dan relasi parent_students.
- Unggah foto profil, PDF langsung, riwayat perubahan otomatis, grafik historis progress, dan reset password mandiri merupakan pekerjaan lanjutan.
- Rekap CSV tersedia; PDF belum tersedia.
- Jangan gunakan data anak sungguhan sebelum konfigurasi Auth, relasi, dan pengujian RLS selesai.
