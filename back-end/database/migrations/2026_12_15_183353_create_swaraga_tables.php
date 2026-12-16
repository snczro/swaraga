<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('provinces', function (Blueprint $table) {
            $table->id();
            $table->string('name')->unique();
            $table->string('island')->nullable();
            $table->timestamps();
        });

        Schema::create('dances', function (Blueprint $table) {
            $table->id();
            $table->foreignId('province_id')->constrained()->cascadeOnDelete();
            $table->string('title');
            $table->string('level'); // Tingkat Dasar, Menengah, Mahir
            $table->string('total_duration');
            $table->unsignedInteger('bpm')->default(100);
            $table->string('thumbnail_url');
            $table->string('video_url')->nullable();
            $table->string('pose_json_url')->nullable(); // Siap untuk data CV MediaPipe
            $table->timestamps();
        });

        Schema::create('dance_steps', function (Blueprint $table) {
            $table->id();
            $table->foreignId('dance_id')->constrained()->cascadeOnDelete();
            $table->unsignedInteger('step_number');
            $table->string('title');
            $table->string('duration');
            $table->text('focus_note');
            $table->unsignedInteger('start_second')->nullable();
            $table->unsignedInteger('end_second')->nullable();
            $table->timestamps();
        });

        Schema::create('user_dance_progress', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('dance_id')->constrained()->cascadeOnDelete();
            $table->foreignId('dance_step_id')->constrained()->cascadeOnDelete();
            $table->boolean('is_completed')->default(false);
            $table->timestamp('completed_at')->nullable();
            $table->timestamps();

            $table->unique(['user_id', 'dance_step_id']);
        });

        Schema::create('archives', function (Blueprint $table) {
            $table->id();
            $table->foreignId('province_id')->constrained()->cascadeOnDelete();
            $table->string('category'); // Cerita Rakyat, Sejarah Tari, Swara & Musik
            $table->string('title');
            $table->text('subtitle');
            $table->string('read_time');
            $table->string('instrument_name');
            $table->string('instrument_duration');
            $table->string('audio_url')->nullable();
            $table->text('quote');
            $table->json('paragraphs');
            $table->string('image_url');
            $table->timestamps();
        });

        Schema::create('user_bookmarks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('archive_id')->constrained()->cascadeOnDelete();
            $table->timestamps();

            $table->unique(['user_id', 'archive_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('user_bookmarks');
        Schema::dropIfExists('archives');
        Schema::dropIfExists('user_dance_progress');
        Schema::dropIfExists('dance_steps');
        Schema::dropIfExists('dances');
        Schema::dropIfExists('provinces');
    }
};