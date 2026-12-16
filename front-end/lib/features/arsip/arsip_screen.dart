import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/culture_service.dart';
import '../../core/theme/app_colors.dart';
import 'arsip_detail_screen.dart'; // sesuaikan dengan nama file aslimu
import '../../core/widgets/commons_image.dart';

class ArsipScreen extends StatefulWidget {
  const ArsipScreen({super.key});

  @override
  State<ArsipScreen> createState() => _ArsipScreenState();
}

class _ArsipScreenState extends State<ArsipScreen> {
  final List<String> _categories = ['Semua', 'Sejarah Tari', 'Cerita Rakyat'];
  String _selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  late Future<List<Map<String, dynamic>>> _archivesFuture;

  @override
  void initState() {
    super.initState();
    _archivesFuture = CultureService().getArchives(
      category: _selectedCategory,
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

  void _loadArchives() {
    setState(() {
      _archivesFuture = CultureService().getArchives(
        category: _selectedCategory,
        search: _searchController.text,
      );
    });
  }

  void _onSearchChanged(String _) {
    setState(() {}); // refresh suffixIcon langsung
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _loadArchives);
  }

  void _onDataChanged() {
    // <-- baru
    if (mounted) _loadArchives();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: const Text(
          'Arsip Budaya',
          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari sejarah tari, cerita rakyat, atau daerah...',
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
                          _loadArchives();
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
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final active = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    _selectedCategory = cat;
                    _loadArchives();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _archivesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: ElevatedButton(
                      onPressed: _loadArchives,
                      child: const Text('Coba Lagi'),
                    ),
                  );
                }

                final archives = snapshot.data ?? [];
                if (archives.isEmpty) {
                  return const Center(
                    child: Text(
                      'Arsip budaya tidak ditemukan.',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: archives.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final archive = archives[index];
                    final province =
                        (archive['province'] as Map?)?['name'] ?? '-';
                    final isBookmarked = archive['is_bookmarked'] == true;

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ArchiveDetailScreen(archive: archive),
                            ),
                          ).then((_) {
                            if (mounted) _loadArchives();
                          }),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CommonsImage(
                              url: (archive['image_url'] ?? '').toString(),
                              height: 150,
                              fallback: Container(
                                height: 150,
                                color: AppColors.primary.withValues(
                                  alpha: 0.12,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${archive['category']} • $province • ${archive['read_time']}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      if (isBookmarked)
                                        const Icon(
                                          Icons.bookmark,
                                          size: 18,
                                          color: AppColors.primary,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    (archive['title'] ?? '').toString(),
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    (archive['subtitle'] ?? '').toString(),
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.muted,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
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
