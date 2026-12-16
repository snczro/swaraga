<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DanceStep extends Model
{
    protected $fillable = [
        'dance_id', 'step_number', 'title', 'duration',
        'focus_note', 'start_second', 'end_second',
    ];
}
