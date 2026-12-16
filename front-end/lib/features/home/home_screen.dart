import 'package:flutter/material.dart';

import '../../core/services/culture_service.dart';
import '../../core/theme/app_colors.dart';
import '../arsip/arsip_detail_screen.dart'; // sesuaikan dengan nama file aslimu
import '../belajar/dance_detail_screen.dart';
import '../../core/widgets/commons_image.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<Map<String, dynamic>> _homeFuture;
  int? _selectedProvinceId;

  @override
  void initState() {
    super.initState();
    _homeFuture = CultureService().getHomeData();
    CultureService.dataVersion.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    CultureService.dataVersion.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) _reload();
  }

  void _reload() {
    setState(() {
      _homeFuture = CultureService().getHomeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _homeFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Gagal memuat beranda',
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reload,
                      child: const Text('Muat Ulang'),
                    ),
                  ],
                ),
              );
            }

            final data = snapshot.data ?? {};
            final provinces = (data['provinces'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final allDances = (data['dances'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
            final allArchives = (data['archives'] as List? ?? [])
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();

            final dances = _selectedProvinceId == null
                ? allDances
                : allDances
                      .where((d) => d['province_id'] == _selectedProvinceId)
                      .toList();
            final archives = _selectedProvinceId == null
                ? allArchives
                : allArchives
                      .where((a) => a['province_id'] == _selectedProvinceId)
                      .toList();

            return RefreshIndicator(
              onRefresh: () async {
                _reload();
                try {
                  await _homeFuture;
                } catch (_) {}
              },
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'SWARAGA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Jelajahi Gerak & Irama Nusantara',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Filter Chip Provinsi
                  if (provinces.isNotEmpty) ...[
                    SizedBox(
                      height: 38,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: const Text('Semua Daerah'),
                              selected: _selectedProvinceId == null,
                              selectedColor: AppColors.primary,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _selectedProvinceId == null
                                    ? Colors.white
                                    : AppColors.ink,
                              ),
                              onSelected: (_) {
                                setState(() => _selectedProvinceId = null);
                              },
                            ),
                          ),
                          ...provinces.map((prov) {
                            final id = prov['id'] as int;
                            final active = _selectedProvinceId == id;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text((prov['name'] ?? '').toString()),
                                selected: active,
                                selectedColor: AppColors.primary,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: active ? Colors.white : AppColors.ink,
                                ),
                                onSelected: (_) {
                                  setState(() => _selectedProvinceId = id);
                                },
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],

                  // Bagian Tarian Pilihan
                  const Text(
                    'Tarian Pilihan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (dances.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        'Belum ada tarian untuk daerah ini.',
                        style: TextStyle(fontSize: 13, color: AppColors.muted),
                      ),
                    )
                  else
                    SizedBox(
                      height: 215,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: dances.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final dance = dances[index];
                          final province =
                              (dance['province'] as Map?)?['name'] ?? '-';
                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DanceDetailScreen(dance: dance),
                              ),
                            ),
                            child: Container(
                              width: 185,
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
                                    url: (dance['thumbnail_url'] ?? '')
                                        .toString(),
                                    height: 115,
                                    fallback: Container(
                                      height: 115,
                                      color: AppColors.primary.withValues(
                                        alpha: 0.12,
                                      ),
                                      child: const Icon(
                                        Icons.theater_comedy,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          province.toString(),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          (dance['title'] ?? '').toString(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${dance['level']} • ${dance['total_duration']}',
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.muted,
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
                      ),
                    ),
                  const SizedBox(height: 28),

                  // Bagian Arsip Budaya
                  const Text(
                    'Arsip Budaya Terbaru',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (archives.isEmpty)
                    const Text(
                      'Belum ada arsip untuk daerah ini.',
                      style: TextStyle(fontSize: 13, color: AppColors.muted),
                    )
                  else
                    ...archives.map((archive) {
                      final province =
                          (archive['province'] as Map?)?['name'] ?? '-';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ArchiveDetailScreen(archive: archive),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.black.withValues(alpha: 0.06),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${archive['category']} • $province',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (archive['title'] ?? '').toString(),
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (archive['subtitle'] ?? '').toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
