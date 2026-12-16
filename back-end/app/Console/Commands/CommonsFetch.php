<?php

namespace App\Console\Commands;

use App\Models\Archive;
use App\Models\Dance;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Http;

class CommonsFetch extends Command
{
    protected $signature = 'commons:fetch
        {type : dance atau archive}
        {id : ID baris di database}
        {file : Judul file Commons, mis. "File:NAMA_FILE.jpg"}
        {--width=960 : Lebar thumbnail (disesuaikan ke ukuran standar Wikimedia)}
        {--force : Lanjut walau lisensi di luar CC0 / CC BY / CC BY-SA / Public domain}
        {--dry-run : Tampilkan hasil tanpa menyimpan}';

    protected $description = 'Ambil gambar + atribusi dari Wikimedia Commons ke tabel dances/archives';

    public function handle(): int
    {
        $id = (int) $this->argument('id');
        $type = $this->argument('type');

        $model = match ($type) {
            'dance' => Dance::find($id),
            'archive' => Archive::find($id),
            default => null,
        };

        if (!$model) {
            $this->error("type harus 'dance' atau 'archive', dan ID {$id} harus ada.");
            return self::FAILURE;
        }

        $title = trim($this->argument('file'));
        if (!str_starts_with(strtolower($title), 'file:')) {
            $title = 'File:' . $title;
        }

        // Wikimedia hanya melayani thumbnail di ukuran standar ini
        $steps = [250, 330, 500, 960, 1280, 1920, 3840];
        $wanted = (int) $this->option('width');
        $width = collect($steps)->first(fn ($s) => $s >= $wanted, 3840);

        $response = Http::withUserAgent(config('services.commons.user_agent'))
            ->timeout(15)
            ->retry(2, 500, throw: false)
            ->get('https://commons.wikimedia.org/w/api.php', [
                'action' => 'query',
                'format' => 'json',
                'formatversion' => 2,
                'titles' => $title,
                'prop' => 'imageinfo',
                'iiprop' => 'url|extmetadata|mime',
                'iiurlwidth' => $width,
            ]);

        if ($response->failed()) {
            $this->error('Commons menjawab HTTP ' . $response->status()
                . ($response->status() === 429 ? ' (kena rate limit, coba lagi nanti)' : ''));
            return self::FAILURE;
        }

        $page = data_get($response->json(), 'query.pages.0');
        $info = data_get($page, 'imageinfo.0');

        if (!$page || data_get($page, 'missing') || !$info) {
            $this->error("File tidak ditemukan: {$title}");
            return self::FAILURE;
        }

        if (!str_starts_with((string) ($info['mime'] ?? ''), 'image/')) {
            $this->error('File ini bukan gambar (' . ($info['mime'] ?? '?') . '). Command ini khusus gambar.');
            return self::FAILURE;
        }

        $meta = fn (string $key): string => $this->clean(data_get($info, "extmetadata.$key.value"));

        $license = $meta('LicenseShortName');
        $licenseUrl = $meta('LicenseUrl');
        $author = mb_substr($meta('Artist'), 0, 250);
        $nonFree = strtolower($meta('NonFree')) === 'true';

        $licenseOk = $license !== ''
            && !$nonFree
            && preg_match('/^(CC0|CC BY|Public domain|PD)/i', $license)
            && !preg_match('/-(NC|ND)\b/i', $license);

        if (!$licenseOk && !$this->option('force')) {
            $this->error("Lisensi '{$license}' di luar daftar aman (CC0 / CC BY / CC BY-SA / Public domain). Pakai --force kalau sudah yakin.");
            return self::FAILURE;
        }

        if (stripos($license, 'SA') !== false) {
            $this->warn('Lisensi share-alike: kalau gambar ini lo edit/crop, hasil editnya harus dirilis dengan lisensi yang sama.');
        }
        if (($restrictions = $meta('Restrictions')) !== '') {
            $this->warn("Ada pembatasan tambahan di file ini: {$restrictions}");
        }

        $thumb = $info['thumburl'] ?? $info['url'];

        $payload = [
            $type === 'dance' ? 'thumbnail_url' : 'image_url' => $thumb,
            'credit_author' => $author !== '' ? $author : null,
            'credit_license' => $license !== '' ? $license : null,
            'credit_license_url' => $licenseUrl !== '' ? $licenseUrl : null,
            'credit_source_url' => $info['descriptionurl'] ?? null,
        ];

        $this->table(['Field', 'Nilai'], collect($payload)->map(fn ($v, $k) => [$k, (string) $v])->values()->all());

        if ($this->option('dry-run')) {
            $this->info('Dry run: tidak ada yang disimpan.');
            return self::SUCCESS;
        }

        $model->update($payload);
        $this->info("Tersimpan ke {$type} #{$id} ({$model->title}).");

        return self::SUCCESS;
    }

    private function clean(mixed $value): string
    {
        return trim(html_entity_decode(strip_tags((string) $value), ENT_QUOTES | ENT_HTML5));
    }
}