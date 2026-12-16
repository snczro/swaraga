import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/culture_service.dart';
import '../../core/theme/app_colors.dart';
import 'dance_detail_screen.dart';
import '../../core/widgets/swaraga_header.dart';

class BelajarScreen extends StatefulWidget {
  const BelajarScreen({super.key});

  @override
  State<BelajarScreen> createState() => _BelajarScreenState();
}

class _BelajarScreenState extends State<BelajarScreen> {
  final List<String> _levels = ['Semua', 'Tingkat Dasar', 'Menengah', 'Mahir'];
  String _selectedLevel = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  late Future<List<Map<String, dynamic>>> _dancesFuture;

  @override
  void initState() {
    super.initState();
    _dancesFuture = CultureService().getDances(
      level: _selectedLevel,
      search: _searchController.text,
    );
    CultureService.dataVersion.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    CultureService.dataVersion.removeListener(_onDataChanged);
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadDances() {
    setState(() {
      _dancesFuture = CultureService().getDances(
        level: _selectedLevel,
        search: _searchController.text,
      );
    });
  }

  void _onSearchChanged(String _) {
    setState(() {}); // refresh suffixIcon langsung
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _loadDances);
  }

  void _onDataChanged() {
    // <-- baru
    if (mounted) _loadDances();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: const SwaragaAppBar(), // was AppBar(title: 'Belajar Tari')
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12), // top was 4
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari nama tarian atau provinsi...',
                hintStyle: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.muted,
                ),
                prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _loadDances();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: Colors.black.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: _levels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final level = _levels[index];
                final active = level == _selectedLevel;
                return ChoiceChip(
                  label: Text(level),
                  selected: active,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    _selectedLevel = level;
                    _loadDances();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _dancesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: ElevatedButton(
                      onPressed: _loadDances,
                      child: const Text('Coba Lagi'),
                    ),
                  );
                }

                final dances = snapshot.data ?? [];
                if (dances.isEmpty) {
                  return const Center(
                    child: Text(
                      'Tarian tidak ditemukan.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: dances.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final dance = dances[index];
                    final province =
                        (dance['province'] as Map?)?['name'] ?? '-';
                    final stepsCount = (dance['steps'] as List? ?? []).length;
                    final doneCount =
                        (dance['completed_step_ids'] as List? ?? []).length;

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DanceDetailScreen(dance: dance),
                            ),
                          ).then((_) {
                            if (mounted) _loadDances();
                          }),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                (dance['thumbnail_url'] ?? '').toString(),
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 76,
                                  height: 76,
                                  color: AppColors.primary.withValues(
                                    alpha: 0.12,
                                  ),
                                  child: const Icon(
                                    Icons.music_note,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$province • ${dance['level']}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    (dance['title'] ?? '').toString(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$doneCount/$stepsCount Tahap Selesai • ${dance['total_duration']}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
