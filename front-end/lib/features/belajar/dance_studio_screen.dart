import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'data/mock_belajar_data.dart';
import 'widgets/belajar_widgets.dart';

class DanceStudioScreen extends StatefulWidget {
  final DanceModule module;

  const DanceStudioScreen({super.key, required this.module});

  @override
  State<DanceStudioScreen> createState() => _DanceStudioScreenState();
}

class _DanceStudioScreenState extends State<DanceStudioScreen> {
  int _selectedStepIndex = 0;
  bool _isPlaying = true;
  bool _isMirrored = false;
  double _playbackSpeed = 1.0;
  int _currentBeat = 1;
  Timer? _beatTimer;

  @override
  void initState() {
    super.initState();
    final firstIncomplete =
        widget.module.steps.indexWhere((s) => !s.isCompleted);
    if (firstIncomplete != -1) {
      _selectedStepIndex = firstIncomplete;
    }
    _startBeatTimer();
  }

  @override
  void dispose() {
    _beatTimer?.cancel();
    super.dispose();
  }

  void _startBeatTimer() {
    _beatTimer?.cancel();
    if (!_isPlaying) return;

    final effectiveBpm = widget.module.bpm * _playbackSpeed;
    final intervalMs = (60000 / effectiveBpm).round();

    _beatTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      if (!mounted) return;
      setState(() {
        _currentBeat = (_currentBeat % 8) + 1;
      });
    });
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    _startBeatTimer();
  }

  void _cycleSpeed() {
    setState(() {
      if (_playbackSpeed == 1.0) {
        _playbackSpeed = 0.75;
      } else if (_playbackSpeed == 0.75) {
        _playbackSpeed = 0.5;
      } else {
        _playbackSpeed = 1.0;
      }
    });
    _startBeatTimer();
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = widget.module.steps[_selectedStepIndex];

    return Scaffold(
      backgroundColor: AppColors.studioBg,
      appBar: AppBar(
        backgroundColor: AppColors.studioBg,
        foregroundColor: AppColors.surfaceElevated,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.module.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.surfaceElevated,
              ),
            ),
            Text(
              '${widget.module.province} • ${widget.module.level}',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.surfaceElevated.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Area Video / Visual Peraga Tari (Mendukung Mode Cermin)
              Container(
                height: 240,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.studioSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.surfaceElevated.withValues(alpha: 0.1),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(
                          _isMirrored ? math.pi : 0.0),
                      child: Image.network(
                        widget.module.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(Icons.directions_run_rounded,
                              color: AppColors.accent, size: 54),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.studioBg.withValues(alpha: 0.35),
                            Colors.transparent,
                            AppColors.studioBg.withValues(alpha: 0.75),
                          ],
                        ),
                      ),
                    ),
                    // Badge Status Mirror & Tempo
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: Row(
                        children: [
                          if (_isMirrored)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'MODE CERMIN AKTIF',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.studioBg,
                                ),
                              ),
                            ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.studioBg.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Tempo ${_playbackSpeed}x',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.surfaceElevated,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Tombol Play/Pause Tengah
                    Center(
                      child: GestureDetector(
                        onTap: _togglePlay,
                        child: Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.accent,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: AppColors.surfaceElevated,
                            size: 34,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. Kontrol Studio: Play/Pause, Mode Cermin, dan Tempo
              Row(
                children: [
                  Expanded(
                    child: _StudioControlButton(
                      icon: _isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      label: _isPlaying ? 'Jeda' : 'Putar',
                      isActive: _isPlaying,
                      onTap: _togglePlay,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StudioControlButton(
                      icon: Icons.flip_rounded,
                      label: 'Cermin',
                      isActive: _isMirrored,
                      onTap: () => setState(() => _isMirrored = !_isMirrored),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StudioControlButton(
                      icon: Icons.speed_rounded,
                      label: '${_playbackSpeed}x',
                      isActive: _playbackSpeed != 1.0,
                      onTap: _cycleSpeed,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 3. Visualizer Ketukan 1 - 8 (Swara)
              SwaraBeatBar(
                currentBeat: _currentBeat,
                isPlaying: _isPlaying,
              ),

              const SizedBox(height: 18),

              // 4. Catatan Fokus Gerakan Aktif
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.studioSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sesi ${currentStep.number}: ${currentStep.title}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surfaceElevated,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Catatan Pelatih: ${currentStep.focusNote}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.surfaceElevated.withValues(alpha: 0.8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 5. Daftar Sesi Gerakan
              const Text(
                'Daftar Sesi Gerakan',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.surfaceElevated,
                ),
              ),
              const SizedBox(height: 10),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.module.steps.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final step = widget.module.steps[index];
                  final isSelected = index == _selectedStepIndex;

                  return GestureDetector(
                    onTap: () => setState(() => _selectedStepIndex = index),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.25)
                            : AppColors.studioSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.surfaceElevated
                                  .withValues(alpha: 0.08),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 15,
                            backgroundColor: step.isCompleted
                                ? AppColors.success
                                : isSelected
                                    ? AppColors.accent
                                    : AppColors.studioBg,
                            child: step.isCompleted
                                ? const Icon(Icons.check_rounded,
                                    size: 16,
                                    color: AppColors.surfaceElevated)
                                : Text(
                                    '${step.number}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: isSelected
                                          ? AppColors.studioBg
                                          : AppColors.surfaceElevated,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.title,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.surfaceElevated,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Durasi ${step.duration}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.surfaceElevated
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.equalizer_rounded
                                : Icons.play_circle_outline_rounded,
                            color: isSelected
                                ? AppColors.accent
                                : AppColors.surfaceElevated
                                    .withValues(alpha: 0.6),
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _StudioControlButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.studioSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isActive
                ? AppColors.accent
                : AppColors.surfaceElevated.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.surfaceElevated, size: 19),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.surfaceElevated,
              ),
            ),
          ],
        ),
      ),
    );
  }
}