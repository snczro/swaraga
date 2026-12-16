-- Data awal demonstrasi Swaraga, diselaraskan dengan API/database/seeders/DatabaseSeeder.php
PRAGMA foreign_keys = ON;

INSERT OR IGNORE INTO provinces (name, island) VALUES
('Bali', 'Bali & Nusa Tenggara'),
('Jawa Timur', 'Jawa'),
('Aceh', 'Sumatera'),
('Sumatera Barat', 'Sumatera'),
('Papua', 'Papua');

-- Gunakan subquery agar script dapat dijalankan setelah schema.sql.
INSERT INTO dances (province_id, title, level, total_duration, bpm, thumbnail_url)
SELECT id, 'Tari Pendet', 'Tingkat Dasar', '25 mnt', 96,
'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800&q=80'
FROM provinces WHERE name = 'Bali'
AND NOT EXISTS (SELECT 1 FROM dances WHERE title = 'Tari Pendet');

INSERT INTO dance_steps (dance_id, step_number, title, duration, focus_note)
SELECT d.id, x.step_number, x.title, x.duration, x.focus_note
FROM dances d
JOIN (
    SELECT 1 AS step_number, 'Sikap Dasar Agem Kanan & Kiri' AS title, '05:20' AS duration, 'Jaga posisi bahu tetap terbuka dan lutut sedikit ditekuk.' AS focus_note
    UNION ALL SELECT 2, 'Ngegol & Gerakan Tangan Ngukel', '06:45', 'Putar pergelangan tangan selaras dengan ketukan kendang.'
    UNION ALL SELECT 3, 'Seledet (Gerakan Mata) & Ekspresi', '06:10', 'Lakukan lirikan tajam pada hitungan ke-4 dan ke-8.'
    UNION ALL SELECT 4, 'Rangkaian Tabur Bunga Penutup', '06:45', 'Gabungkan seluruh rangkaian dengan iringan gamelan penuh.'
) x
WHERE d.title = 'Tari Pendet'
AND NOT EXISTS (SELECT 1 FROM dance_steps s WHERE s.dance_id = d.id AND s.step_number = x.step_number);

INSERT INTO dances (province_id, title, level, total_duration, bpm, thumbnail_url)
SELECT id, 'Tari Remo', 'Menengah', '35 mnt', 112,
'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80'
FROM provinces WHERE name = 'Jawa Timur'
AND NOT EXISTS (SELECT 1 FROM dances WHERE title = 'Tari Remo');

INSERT INTO dance_steps (dance_id, step_number, title, duration, focus_note)
SELECT d.id, x.step_number, x.title, x.duration, x.focus_note
FROM dances d
JOIN (
    SELECT 1 AS step_number, 'Tanjak & Hentakan Gongseng' AS title, '08:15' AS duration, 'Hentakkan kaki kanan dengan tegas untuk membunyikan lonceng.' AS focus_note
    UNION ALL SELECT 2, 'Gedrug & Kebasan Sampur', '09:30', 'Tepis selendang dengan pergelangan tangan secara dinamis.'
) x
WHERE d.title = 'Tari Remo'
AND NOT EXISTS (SELECT 1 FROM dance_steps s WHERE s.dance_id = d.id AND s.step_number = x.step_number);

INSERT INTO dances (province_id, title, level, total_duration, bpm, thumbnail_url)
SELECT id, 'Tari Saman', 'Mahir', '40 mnt', 128,
'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80'
FROM provinces WHERE name = 'Aceh'
AND NOT EXISTS (SELECT 1 FROM dances WHERE title = 'Tari Saman');

INSERT INTO dance_steps (dance_id, step_number, title, duration, focus_note)
SELECT d.id, x.step_number, x.title, x.duration, x.focus_note
FROM dances d
JOIN (
    SELECT 1 AS step_number, 'Duduk Bersimpuh & Salam Pembuka' AS title, '07:00' AS duration, 'Tegakkan punggung dan rapatkan bahu untuk kekompakan formasi.' AS focus_note
    UNION ALL SELECT 2, 'Tepuk Dada & Paha (Tempo Sedang)', '11:20', 'Pastikan suara tepukan terdengar serempak dan jelas.'
) x
WHERE d.title = 'Tari Saman'
AND NOT EXISTS (SELECT 1 FROM dance_steps s WHERE s.dance_id = d.id AND s.step_number = x.step_number);

INSERT INTO archives (province_id, category, title, subtitle, read_time, instrument_name, instrument_duration, quote, paragraphs, image_url)
SELECT id, 'Sejarah Tari', 'Filosofi Gerak & Harmoni Tari Saman',
'Bagaimana tepukan dada dan syair Gayo menyatukan irama kolektif tanpa alat musik.',
'4 mnt baca', 'Syair & Tepukan Saman Gayo', '01:45',
'Dalam Saman, tubuh penari adalah instrumen itu sendiri—suara dan gerak lahir dari satu napas yang sama.',
'["Tari Saman berasal dari dataran tinggi Gayo, Aceh Tenggara, yang awalnya dikembangkan oleh Syekh Saman sebagai media dakwah dan silaturahmi masyarakat.","Keunikan utama tarian ini terletak pada ketiadaan alat musik pengiring eksternal. Seluruh dinamika tempo dikendalikan oleh syair Syekh dan suara perkusi alami dari tepukan tangan ke dada serta paha para penari."]',
'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80'
FROM provinces WHERE name = 'Aceh'
AND NOT EXISTS (SELECT 1 FROM archives WHERE title = 'Filosofi Gerak & Harmoni Tari Saman');

INSERT INTO archives (province_id, category, title, subtitle, read_time, instrument_name, instrument_duration, quote, paragraphs, image_url)
SELECT id, 'Cerita Rakyat', 'Legenda Klono Sewandono & Reog Ponorogo',
'Kisah perjalanan spiritual dan ketangguhan di balik topeng Dadak Merak.',
'6 mnt baca', 'Tabuh Kenong & Terompet Reog', '02:15',
'Topeng Singa Barong bukan sekadar beban fisik, melainkan simbol pengendalian ego manusia.',
'["Reog Ponorogo berakar dari kisah perjalanan Raja Klono Sewandono dari Kerajaan Bantarangin yang meminang Putri Sanggalangit dari Kediri.","Setiap elemen penari mewakili keseimbangan antara kekuatan raga, kelincahan, dan kebijaksanaan batin."]',
'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80'
FROM provinces WHERE name = 'Jawa Timur'
AND NOT EXISTS (SELECT 1 FROM archives WHERE title = 'Legenda Klono Sewandono & Reog Ponorogo');
