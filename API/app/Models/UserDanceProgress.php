<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class UserDanceProgress extends Model
{
    protected $table = 'user_dance_progress';

    protected $fillable = [
        'user_id',
        'dance_id',
        'dance_step_id',
        'is_completed',
        'completed_at',
    ];

    protected $casts = [
        'is_completed' => 'boolean',
    ];
}