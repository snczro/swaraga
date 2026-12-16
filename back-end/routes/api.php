<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CultureController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    // Tanpa login, dibatasi jumlah percobaannya
    Route::post('/auth/register', [AuthController::class, 'register'])->middleware('throttle:register');
    Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:login');
    Route::post('/auth/forgot-password', [AuthController::class, 'forgotPassword'])->middleware('throttle:forgot-password');

    // Wajib login
    Route::middleware('auth:sanctum')->group(function () {
        Route::post('/auth/logout', [AuthController::class, 'logout']);
        Route::get('/home', [CultureController::class, 'home']);
        Route::get('/dances', [CultureController::class, 'dances']);
        Route::post('/dances/steps/{step}/complete', [CultureController::class, 'completeStep']);
        Route::get('/archives', [CultureController::class, 'archives']);
        Route::post('/archives/{archive}/bookmark', [CultureController::class, 'toggleBookmark']);
        Route::get('/profile', [CultureController::class, 'profile']);
        Route::get('/bookmarks', [CultureController::class, 'bookmarks']);
        Route::put('/profile', [CultureController::class, 'updateProfile']);
    });
});