<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        foreach (['dances', 'archives'] as $table) {
            Schema::table($table, function (Blueprint $t) {
                $t->string('credit_author')->nullable();
                $t->string('credit_license', 100)->nullable();
                $t->string('credit_license_url', 500)->nullable();
                $t->string('credit_source_url', 500)->nullable();
            });
        }
    }

    public function down(): void
    {
        foreach (['dances', 'archives'] as $table) {
            Schema::table($table, function (Blueprint $t) {
                $t->dropColumn([
                    'credit_author', 'credit_license',
                    'credit_license_url', 'credit_source_url',
                ]);
            });
        }
    }
};