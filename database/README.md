# Swaraga Database (SQLite)

Folder ini berisi artefak database untuk repository Swaraga: schema SQL, data awal, dan dokumentasi relasi. DBMS yang digunakan project saat ini adalah **SQLite**, sesuai `API/.env.example` (`DB_CONNECTION=sqlite`).

## Isi folder

- `schema/schema.sql` — definisi tabel, primary key, foreign key, unique constraint, dan index.
- `seeders/initial_data.sql` — data demonstrasi provinsi, tarian, langkah tarian, dan arsip budaya yang diselaraskan dengan Laravel `DatabaseSeeder`.
- `erd/ERD.md` — diagram relasi dalam format Mermaid.
- `scripts/init_db.py` — membuat file SQLite baru dan menjalankan schema serta seed.

## Membuat database SQLite mandiri

Dari root repository:

```bash
python db/scripts/init_db.py
```

Perintah tersebut menghasilkan `db/swaraga.sqlite`. Untuk membuat ulang dari kondisi kosong, hapus file `db/swaraga.sqlite` terlebih dahulu, lalu jalankan perintah yang sama.

Alternatif menggunakan SQLite CLI:

```bash
sqlite3 db/swaraga.sqlite < db/schema/schema.sql
sqlite3 db/swaraga.sqlite < db/seeders/initial_data.sql
```

## Menjalankan database untuk Laravel API

Laravel pada project ini menggunakan database default di `API/database/database.sqlite`. Database mandiri di folder ini **tidak otomatis dipakai oleh Laravel**. Untuk menyiapkan database Laravel dari migration dan seeder resminya:

```bash
cd API
# Windows PowerShell
New-Item -ItemType File -Force database/database.sqlite
php artisan migrate --seed
```

Pastikan `.env` berisi:

```env
DB_CONNECTION=sqlite
DB_DATABASE=database/database.sqlite
```

Jika `DB_DATABASE` tidak diisi, konfigurasi Laravel project ini menggunakan `API/database/database.sqlite` secara default.

## Sinkronisasi dan sumber kebenaran

Migration Laravel di `API/database/migrations/` adalah **sumber kebenaran operasional** yang dipakai aplikasi. File SQL pada folder `db/` disediakan sebagai script database mandiri untuk kebutuhan dokumentasi, pemeriksaan, dan demonstrasi tugas. Jika migration Laravel berubah, perbarui `schema.sql` dan `initial_data.sql` agar tetap konsisten. Jangan menjalankan keduanya ke database yang sama setelah migration Laravel dijalankan.

## Catatan

- File database `.sqlite` hasil generate tidak wajib di-commit; umumnya cukup commit script SQL agar database dapat dibuat ulang.
- Jangan commit `.env`, password asli, token, atau data pribadi pengguna.
- `migrations`, `cache`, `jobs`, dan tabel pendukung Laravel juga dicantumkan di schema untuk merepresentasikan struktur project. Tabel `migrations` dikelola Laravel sendiri.
