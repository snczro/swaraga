import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../core/services/culture_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/commons_image.dart';
import '../../core/widgets/credit_line.dart';

class ArchiveDetailScreen extends StatefulWidget {
  final Map<String, dynamic> archive;

  const ArchiveDetailScreen({super.key, required this.archive});

  @override
  State<ArchiveDetailScreen> createState() => _ArchiveDetailScreenState();
}

class _ArchiveDetailScreenState extends State<ArchiveDetailScreen> {
  bool _bookmarked = false;
  bool _savingBookmark = false;

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _bookmarked = widget.archive['is_bookmarked'] == true;
    _setupAudioListeners();
  }

  void _setupAudioListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() => _isPlaying = state == PlayerState.playing);
    });

    _audioPlayer.onDurationChanged.listen((d) {
      if (!mounted) return;
      setState(() => _duration = d);
    });

    _audioPlayer.onPositionChanged.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _toggleAudio() async {
    final audioUrl = (widget.archive['audio_url'] ?? '').toString().trim();
    if (audioUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('File audio instrumen belum tersedia.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(UrlSource(audioUrl));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memutar audio instrumen.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _toggleBookmark() async {
    final id = widget.archive['id'] as int;
    setState(() => _savingBookmark = true);
    try {
      final result = await CultureService().toggleBookmark(id);
      if (!mounted) return;
      setState(() {
        _bookmarked = result;
        widget.archive['is_bookmarked'] = result;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result ? 'Disimpan ke arsip favorit' : 'Dihapus dari simpanan',
          ),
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
      if (mounted) setState(() => _savingBookmark = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final archive = widget.archive;
    final province = (archive['province'] as Map?)?['name'] ?? '-';
    final paragraphs = (archive['paragraphs'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    final instrumentName = (archive['instrument_name'] ?? '').toString().trim();
    final instrumentDuration = (archive['instrument_duration'] ?? '00:00')
        .toString();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.ink),
        actions: [
          IconButton(
            onPressed: _savingBookmark ? null : _toggleBookmark,
            icon: Icon(
              _bookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '${archive['category']} • $province • ${archive['read_time']}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            (archive['title'] ?? '').toString(),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: CommonsImage(
              url: (archive['image_url'] ?? '').toString(),
              height: 200,
            ),
          ),
          CreditLine(data: archive),

          // Kartu Pemutar Audio Instrumen Tradisional
          if (instrumentName.isNotEmpty) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: _toggleAudio,
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.primary,
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'IRINGAN INSTRUMEN',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              instrumentName,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _duration > Duration.zero
                            ? '${_formatDuration(_position)} / ${_formatDuration(_duration)}'
                            : instrumentDuration,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  if (_duration > Duration.zero) ...[
                    const SizedBox(height: 6),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 6,
                        ),
                        overlayShape: SliderComponentShape.noOverlay,
                      ),
                      child: Slider(
                        activeColor: AppColors.primary,
                        inactiveColor: AppColors.primary.withValues(
                          alpha: 0.15,
                        ),
                        value: _position.inMilliseconds
                            .clamp(0, _duration.inMilliseconds)
                            .toDouble(),
                        max: _duration.inMilliseconds.toDouble(),
                        onChanged: (value) async {
                          await _audioPlayer.seek(
                            Duration(milliseconds: value.toInt()),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          if (archive['quote'] != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '"${archive['quote']}"',
                style: const TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: AppColors.ink,
                  height: 1.45,
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          ...paragraphs.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                p,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppColors.ink,
                  height: 1.65,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
