<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Auth\Notifications\ResetPassword;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    private const TOKEN_NAME = 'swaraga-mobile';

    public function register(Request $request): JsonResponse
    {
        $request->merge(['email' => $this->normalizeEmail($request->input('email'))]);

        $data = $request->validate([
            'name' => 'required|string|min:2|max:100',
            'email' => 'required|email|max:255|unique:users,email',
            'password' => 'required|string|min:8|max:72|confirmed',
        ]);

        $user = User::create([
            'name' => trim($data['name']),
            'email' => $data['email'],
            'password' => Hash::make($data['password']),
        ]);

        // Tanpa token: pengguna masuk lewat halaman Masuk
        return response()->json(['user' => $this->publicUser($user)], 201);
    }

    public function login(Request $request): JsonResponse
    {
        $request->merge(['email' => $this->normalizeEmail($request->input('email'))]);

        $data = $request->validate([
            'email' => 'required|email|max:255',
            'password' => 'required|string|max:72',
        ]);

        // LOWER() supaya akun lama yang emailnya campur huruf besar tetap bisa masuk
        $user = User::whereRaw('LOWER(email) = ?', [$data['email']])->first();

        // Hash::check tetap dijalankan walau user tidak ada,
        // supaya waktu respons tidak membocorkan email yang terdaftar
        $passwordOk = Hash::check($data['password'], $user?->password ?? $this->dummyHash());

        if (!$user || !$passwordOk) {
            throw ValidationException::withMessages([
                'email' => ['Email atau kata sandi tidak sesuai.'],
            ]);
        }

        // Satu sesi aktif per perangkat: cabut token lama agar tidak menumpuk
        $user->tokens()->where('name', self::TOKEN_NAME)->delete();

        $token = $user->createToken(self::TOKEN_NAME)->plainTextToken;

        return response()->json([
            'user' => $this->publicUser($user),
            'token' => $token,
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Berhasil keluar akun.']);
    }

    public function forgotPassword(Request $request): JsonResponse
    {
        $request->merge(['email' => $this->normalizeEmail($request->input('email'))]);

        $data = $request->validate(['email' => 'required|email|max:255']);

        ResetPassword::createUrlUsing(
            fn ($user, $token) => rtrim(config('app.url'), '/') . "/reset-password/$token?email=" . urlencode($user->email)
        );

        Password::sendResetLink($data);

        // Respons selalu sama, ada atau tidaknya email
        return response()->json(['message' => 'Jika email terdaftar, link reset sudah dikirim.']);
    }

    private function normalizeEmail(mixed $email): string
    {
        return Str::lower(trim((string) $email));
    }

    private function publicUser(User $user): array
    {
        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
        ];
    }

    private function dummyHash(): string
    {
        return Cache::rememberForever('auth.dummy_hash', fn () => Hash::make(Str::random(32)));
    }
}