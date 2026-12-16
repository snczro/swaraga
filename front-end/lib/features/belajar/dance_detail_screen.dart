import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../core/services/culture_service.dart';
import '../../core/theme/app_colors.dart';
import 'pose_practice_screen.dart'; // sesuaikan path dengan file aslimu
import '../../core/widgets/commons_image.dart';
import '../../core/widgets/credit_line.dart';

class DanceDetailScreen extends StatefulWidget {
  final Map<String, dynamic> dance;

  const DanceDetailScreen({super.key, required this.dance});

  @override
  State<DanceDetailScreen> createState() => _DanceDetailScreenState();
}

class _DanceDetailScreenState extends State<DanceDetailScreen> {
  final Set<int> _completedStepIds = {};
  int? _loadingStepId;

  VideoPlayerController? _videoController;
  bool _videoInitialized = false;
  double _playbackSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    final savedIds = widget.dance['completed_step_ids'] as List? ?? [];
    _completedStepIds.addAll(savedIds.map((e) => int.parse(e.toString())));
    _initVideoPlayer();
  }

  Future<void> _initVideoPlayer() async {
    final videoUrl = (widget.dance['video_url'] ?? '').toString().trim();
    if (videoUrl.isEmpty) return;

    final controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    _videoController = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() => _videoInitialized = true);
    } catch (_) {
      // Fallback ke thumbnail gambar jika URL video gagal dimuat
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _changeSpeed(double speed) async {
    if (_videoController == null || !_videoInitialized) return;
    await _videoController!.setPlaybackSpeed(speed);
    if (!mounted) return;
    setState(() => _playbackSpeed = speed);
  }

  Future<void> _markStepDone(int stepId) async {
    setState(() => _loadingStepId = stepId);
    try {
      await CultureService().completeDanceStep(stepId);
      if (!mounted) return;
      setState(() {
        _completedStepIds.add(stepId);
        widget.dance['completed_step_ids'] = _completedStepIds.toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Progres latihan berhasil disimpan!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _loadingStepId = null);
    }
  }

  Widget _buildMediaHeader(Map<String, dynamic> dance) {
    if (_videoController != null && _videoInitialized) {
      final isPlaying = _videoController!.value.isPlaying;
      return Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: _videoController!.value.aspectRatio,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  VideoPlayer(_videoController!),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        isPlaying
                            ? _videoController!.pause()
                            : _videoController!.play();
                      });
                    },
                    child: Container(
                      color: Colors.black26,
                      alignment: Alignment.center,
                      child: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.black54,
                        child: Icon(
                          isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Kecepatan Latihan:',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(width: 8),
              for (final speed in [0.5, 0.75, 1.0])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${speed}x'),
                    selected: _playbackSpeed == speed,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _playbackSpeed == speed
                          ? Colors.white
                          : AppColors.ink,
                    ),
                    onSelected: (_) => _changeSpeed(speed),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: CommonsImage(
        url: (dance['thumbnail_url'] ?? '').toString(),
        height: 200,
        fallback: Container(
          height: 200,
          color: AppColors.primary.withValues(alpha: 0.12),
          child: const Icon(
            Icons.theater_comedy,
            size: 48,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dance = widget.dance;
    final province = (dance['province'] as Map?)?['name'] ?? '-';
    final steps = (dance['steps'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.ink),
        title: Text(
          (dance['title'] ?? 'Detail Tarian').toString(),
          style: const TextStyle(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildMediaHeader(dance),
          CreditLine(data: dance),
          const SizedBox(height: 16),
          Text(
            '$province • ${dance['level']} • ${dance['bpm']} BPM',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                final firstUnfinished = steps.firstWhere(
                  (s) => !_completedStepIds.contains(s['id']),
                  orElse: () =>
                      steps.isNotEmpty ? steps.first : <String, dynamic>{},
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PosePracticeScreen(
                      dance: dance,
                      currentStep: firstUnfinished.isEmpty
                          ? null
                          : firstUnfinished,
                    ),
                  ),
                ).then((_) {
                  if (!mounted) return;
                  final saved =
                      widget.dance['completed_step_ids'] as List? ?? [];
                  setState(() {
                    _completedStepIds
                      ..clear()
                      ..addAll(saved.map((e) => int.parse(e.toString())));
                  });
                });
              },
              icon: const Icon(Icons.videocam_outlined, color: Colors.white),
              label: const Text(
                'Mulai Latihan Kamera',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Tahapan Gerakan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 12),
          ...steps.map((step) {
            final stepId = step['id'] as int;
            final isDone = _completedStepIds.contains(stepId);
            final isLoading = _loadingStepId == stepId;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDone
                      ? AppColors.primary
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: isDone
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.12),
                        child: Text(
                          '${step['step_number']}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDone ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          (step['title'] ?? '').toString(),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        (step['duration'] ?? '').toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  if (step['focus_note'] != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      step['focus_note'].toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: isLoading ? null : () => _markStepDone(stepId),
                      icon: isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              isDone
                                  ? Icons.check_circle
                                  : Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.primary,
                            ),
                      label: Text(
                        isDone ? 'Selesai Dipelajari' : 'Tandai Selesai',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
