<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Archive extends Model
{
    protected $fillable = [
    'province_id', 'category', 'title', 'subtitle', 'read_time',
    'instrument_name', 'instrument_duration', 'audio_url',
    'quote', 'paragraphs', 'image_url',
    'credit_author', 'credit_license', 'credit_license_url', 'credit_source_url',
];

    protected $casts = [
        'paragraphs' => 'array',
    ];

    public function province()
    {
        return $this->belongsTo(Province::class);
    }
}