<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::get('/reset-password/{token}', function (string $token) {
    return \Illuminate\Support\Facades\Blade::render(<<<'BLADE'
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <h3>Kata sandi baru Swaraga</h3>
        @if ($errors->any()) <p>{{ $errors->first() }}</p> @endif
        <form method="POST" action="/reset-password">
            @csrf
            <input type="hidden" name="token" value="{{ $token }}">
            <input type="hidden" name="email" value="{{ request('email') }}">
            <p><input type="password" name="password" placeholder="Kata sandi baru"></p>
            <p><input type="password" name="password_confirmation" placeholder="Ulangi kata sandi"></p>
            <button>Simpan</button>
        </form>
    BLADE, ['token' => $token, 'errors' => session('errors') ?? new \Illuminate\Support\ViewErrorBag]);
});

Route::post('/reset-password', function (\Illuminate\Http\Request $request) {
    $data = $request->validate([
        'token' => 'required',
        'email' => 'required|email',
        'password' => 'required|min:8|confirmed',
    ]);

    $status = \Illuminate\Support\Facades\Password::reset($data, function ($user, $password) {
        $user->update(['password' => \Illuminate\Support\Facades\Hash::make($password)]);
        $user->tokens()->delete();
    });

    return $status === \Illuminate\Support\Facades\Password::PASSWORD_RESET
        ? 'Kata sandi berhasil diubah. Silakan masuk lewat aplikasi.'
        : 'Link tidak valid atau kedaluwarsa. Minta link baru dari aplikasi.';
})->middleware('throttle:5,1');