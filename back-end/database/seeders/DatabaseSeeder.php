<?php

namespace Database\Seeders;

use App\Models\Archive;
use App\Models\Dance;
use App\Models\Province;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        if (app()->environment('local')) {
    User::updateOrCreate(
        ['email' => 'al.swaraga@email.com'],
        [
            'name' => 'Al',
            'password' => Hash::make('password123'),
        ]
    );
}

        $bali = Province::firstOrCreate(['name' => 'Bali'], ['island' => 'Bali & Nusa Tenggara']);
        $jatim = Province::firstOrCreate(['name' => 'Jawa Timur'], ['island' => 'Jawa']);
        $aceh = Province::firstOrCreate(['name' => 'Aceh'], ['island' => 'Sumatera']);
        $sumbar = Province::firstOrCreate(['name' => 'Sumatera Barat'], ['island' => 'Sumatera']);
        $papua = Province::firstOrCreate(['name' => 'Papua'], ['island' => 'Papua']);

        // 1. Tari Pendet
        $pendet = Dance::create([
            'province_id' => $bali->id,
            'title' => 'Tari Pendet',
            'level' => 'Tingkat Dasar',
            'total_duration' => '25 mnt',
            'bpm' => 96,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800&q=80',
        ]);

        $pendet->steps()->createMany([
            [
                'step_number' => 1,
                'title' => 'Sikap Dasar Agem Kanan & Kiri',
                'duration' => '05:20',
                'focus_note' => 'Jaga posisi bahu tetap terbuka dan lutut sedikit ditekuk.',
            ],
            [
                'step_number' => 2,
                'title' => 'Ngegol & Gerakan Tangan Ngukel',
                'duration' => '06:45',
                'focus_note' => 'Putar pergelangan tangan selaras dengan ketukan kendang.',
            ],
            [
                'step_number' => 3,
                'title' => 'Seledet (Gerakan Mata) & Ekspresi',
                'duration' => '06:10',
                'focus_note' => 'Lakukan lirikan tajam pada hitungan ke-4 dan ke-8.',
            ],
            [
                'step_number' => 4,
                'title' => 'Rangkaian Tabur Bunga Penutup',
                'duration' => '06:45',
                'focus_note' => 'Gabungkan seluruh rangkaian dengan iringan gamelan penuh.',
            ],
        ]);

        // 2. Tari Remo
        $remo = Dance::create([
            'province_id' => $jatim->id,
            'title' => 'Tari Remo',
            'level' => 'Menengah',
            'total_duration' => '35 mnt',
            'bpm' => 112,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80',
        ]);

        $remo->steps()->createMany([
            [
                'step_number' => 1,
                'title' => 'Tanjak & Hentakan Gongseng',
                'duration' => '08:15',
                'focus_note' => 'Hentakkan kaki kanan dengan tegas untuk membunyikan lonceng.',
            ],
            [
                'step_number' => 2,
                'title' => 'Gedrug & Kebasan Sampur',
                'duration' => '09:30',
                'focus_note' => 'Tepis selendang dengan pergelangan tangan secara dinamis.',
            ],
        ]);

        // 3. Tari Saman
        $saman = Dance::create([
            'province_id' => $aceh->id,
            'title' => 'Tari Saman',
            'level' => 'Mahir',
            'total_duration' => '40 mnt',
            'bpm' => 128,
            'thumbnail_url' => 'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80',
        ]);

        $saman->steps()->createMany([
            [
                'step_number' => 1,
                'title' => 'Duduk Bersimpuh & Salam Pembuka',
                'duration' => '07:00',
                'focus_note' => 'Tegakkan punggung dan rapatkan bahu untuk kekompakan formasi.',
            ],
            [
                'step_number' => 2,
                'title' => 'Tepuk Dada & Paha (Tempo Sedang)',
                'duration' => '11:20',
                'focus_note' => 'Pastikan suara tepukan terdengar serempak dan jelas.',
            ],
        ]);

        // 4. Archives
        Archive::create([
            'province_id' => $aceh->id,
            'category' => 'Sejarah Tari',
            'title' => 'Filosofi Gerak & Harmoni Tari Saman',
            'subtitle' => 'Bagaimana tepukan dada dan syair Gayo menyatukan irama kolektif tanpa alat musik.',
            'read_time' => '4 mnt baca',
            'instrument_name' => 'Syair & Tepukan Saman Gayo',
            'instrument_duration' => '01:45',
            'quote' => 'Dalam Saman, tubuh penari adalah instrumen itu sendiri—suara dan gerak lahir dari satu napas yang sama.',
            'paragraphs' => [
                'Tari Saman berasal dari dataran tinggi Gayo, Aceh Tenggara, yang awalnya dikembangkan oleh Syekh Saman sebagai media dakwah dan silaturahmi masyarakat.',
                'Keunikan utama tarian ini terletak pada ketiadaan alat musik pengiring eksternal. Seluruh dinamika tempo dikendalikan oleh syair Syekh dan suara perkusi alami dari tepukan tangan ke dada serta paha para penari.',
            ],
            'image_url' => 'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80',
        ]);

        Archive::create([
            'province_id' => $jatim->id,
            'category' => 'Cerita Rakyat',
            'title' => 'Legenda Klono Sewandono & Reog Ponorogo',
            'subtitle' => 'Kisah perjalanan spiritual dan ketangguhan di balik topeng Dadak Merak.',
            'read_time' => '6 mnt baca',
            'instrument_name' => 'Tabuh Kenong & Terompet Reog',
            'instrument_duration' => '02:15',
            'quote' => 'Topeng Singa Barong bukan sekadar beban fisik, melainkan simbol pengendalian ego manusia.',
            'paragraphs' => [
                'Reog Ponorogo berakar dari kisah perjalanan Raja Klono Sewandono dari Kerajaan Bantarangin yang meminang Putri Sanggalangit dari Kediri.',
                'Setiap elemen penari mewakili keseimbangan antara kekuatan raga, kelincahan, dan kebijaksanaan batin.',
            ],
            'image_url' => 'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80',
        ]);
    }
}