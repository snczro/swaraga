<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\UserDanceProgress;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use App\Models\Archive;
use App\Models\Dance;
use App\Models\DanceStep;
use App\Models\Province;
use App\Models\UserBookmark;

class CultureController extends Controller
{
    public function home(Request $request): JsonResponse
    {
        $userId = $request->user()->id;

        $completedStepIds = UserDanceProgress::where('user_id', $userId)
            ->pluck('dance_step_id')
            ->toArray();

        $bookmarkedArchiveIds = UserBookmark::where('user_id', $userId)
            ->pluck('archive_id')
            ->toArray();

        $dances = Dance::with(['province', 'steps'])
            ->take(5)
            ->get()
            ->map(function ($dance) use ($completedStepIds) {
                $dance->completed_step_ids = $dance->steps
                    ->pluck('id')
                    ->intersect($completedStepIds)
                    ->values();
                return $dance;
            });

        $archives = Archive::with('province')
            ->take(5)
            ->get()
            ->map(function ($archive) use ($bookmarkedArchiveIds) {
                $archive->is_bookmarked = in_array($archive->id, $bookmarkedArchiveIds);
                return $archive;
            });

        return response()->json([
            'provinces' => Province::all(),
            'dances' => $dances,
            'archives' => $archives,
        ]);
    }

    public function dances(Request $request): JsonResponse
    {
        $userId = $request->user()->id;
        $completedStepIds = UserDanceProgress::where('user_id', $userId)
            ->pluck('dance_step_id')
            ->toArray();

        $query = Dance::with(['province', 'steps']);

        if ($request->filled('level')) {
            $query->where('level', $request->string('level'));
        }

        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }

        if ($request->filled('search')) {
            $keyword = '%' . $request->string('search') . '%';
            $query->where(function ($q) use ($keyword) {
                $q->where('title', 'like', $keyword)
                  ->orWhereHas('province', fn ($p) => $p->where('name', 'like', $keyword));
            });
        }

        $dances = $query->get()->map(function ($dance) use ($completedStepIds) {
            $dance->completed_step_ids = $dance->steps
                ->pluck('id')
                ->intersect($completedStepIds)
                ->values();
            return $dance;
        });

        return response()->json($dances);
    }

    public function completeStep(Request $request, DanceStep $step): JsonResponse
{
    $progress = UserDanceProgress::updateOrCreate(
        [
            'user_id' => $request->user()->id,
            'dance_step_id' => $step->id,
        ],
        [
            'dance_id' => $step->dance_id,
            'is_completed' => true,
            'completed_at' => now(),
        ]
    );

    return response()->json([
        'message' => 'Progres gerakan berhasil disimpan.',
        'progress' => $progress,
    ]);
}

    public function archives(Request $request): JsonResponse
    {
        $userId = $request->user()->id;
        $bookmarkedArchiveIds = UserBookmark::where('user_id', $userId)
            ->pluck('archive_id')
            ->toArray();

        $query = Archive::with('province');

        if ($request->filled('category')) {
            $query->where('category', $request->string('category'));
        }

        if ($request->filled('province_id')) {
            $query->where('province_id', $request->integer('province_id'));
        }

        if ($request->filled('search')) {
            $keyword = '%' . $request->string('search') . '%';
            $query->where(function ($q) use ($keyword) {
                $q->where('title', 'like', $keyword)
                  ->orWhere('subtitle', 'like', $keyword)
                  ->orWhereHas('province', fn ($p) => $p->where('name', 'like', $keyword));
            });
        }

        $archives = $query->get()->map(function ($archive) use ($bookmarkedArchiveIds) {
            $archive->is_bookmarked = in_array($archive->id, $bookmarkedArchiveIds);
            return $archive;
        });

        return response()->json($archives);
    }

    public function toggleBookmark(Request $request, Archive $archive): JsonResponse
    {
        $userId = $request->user()->id;

        $existing = UserBookmark::where('user_id', $userId)
            ->where('archive_id', $archive->id)
            ->first();

        if ($existing) {
            $existing->delete();
            return response()->json([
                'message' => 'Arsip dihapus dari simpanan.',
                'bookmarked' => false,
            ]);
        }

        UserBookmark::create([
            'user_id' => $userId,
            'archive_id' => $archive->id,
        ]);

        return response()->json([
            'message' => 'Arsip berhasil disimpan.',
            'bookmarked' => true,
        ]);
    }

    public function profile(Request $request): JsonResponse
    {
        $user = $request->user();

        $completedStepIds = UserDanceProgress::where('user_id', $user->id)
            ->pluck('dance_step_id');

        $dancesLearned = DanceStep::whereIn('id', $completedStepIds)
            ->distinct('dance_id')
            ->count('dance_id');

        return response()->json([
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
            ],
            'stats' => [
                'dances_learned' => $dancesLearned,
                'sessions_completed' => $completedStepIds->count(),
                'saved_archives' => UserBookmark::where('user_id', $user->id)->count(),
            ],
        ]);
    }

    public function bookmarks(Request $request): JsonResponse
    {
        $userId = $request->user()->id;
        $bookmarkedIds = UserBookmark::where('user_id', $userId)
            ->pluck('archive_id')
            ->toArray();

        $archives = Archive::with('province')
            ->whereIn('id', $bookmarkedIds)
            ->get()
            ->map(function ($archive) {
                $archive->is_bookmarked = true;
                return $archive;
            });

        return response()->json($archives);
    }
    public function updateProfile(Request $request): JsonResponse
    {
        $user = $request->user();

        $validated = $request->validate([
            'name' => 'required|string|max:255',
        ]);

        $user->update([
            'name' => $validated['name'],
        ]);

        return response()->json([
            'message' => 'Profil berhasil diperbarui.',
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email,
            ],
        ]);
    }
}