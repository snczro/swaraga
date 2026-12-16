<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Dance extends Model
{
    protected $fillable = [
    'province_id', 'title', 'level', 'total_duration',
    'bpm', 'thumbnail_url', 'video_url', 'pose_json_url',
    'credit_author', 'credit_license', 'credit_license_url', 'credit_source_url',
];

    public function province()
    {
        return $this->belongsTo(Province::class);
    }

    public function steps()
    {
        return $this->hasMany(DanceStep::class)->orderBy('step_number');
    }
}
