class DanceLesson {
  final String id;
  final String title;
  final String province;
  final String level;
  final int sessions;
  final String duration;
  final String imageUrl;

  const DanceLesson({
    required this.id,
    required this.title,
    required this.province,
    required this.level,
    required this.sessions,
    required this.duration,
    required this.imageUrl,
  });
}

class CultureArchive {
  final String id;
  final String title;
  final String province;
  final String category;
  final String readTime;
  final String imageUrl;

  const CultureArchive({
    required this.id,
    required this.title,
    required this.province,
    required this.category,
    required this.readTime,
    required this.imageUrl,
  });
}

class MockCultureData {
  static const List<String> provinces = [
    'Semua',
    'Bali',
    'Jawa Timur',
    'Aceh',
    'Sumatera Barat',
    'Papua',
  ];

  static const List<DanceLesson> lessons = [
    DanceLesson(
      id: 'd1',
      title: 'Belajar Tari Pendet',
      province: 'Bali',
      level: 'Tingkat Dasar',
      sessions: 4,
      duration: '25 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800&q=80',
    ),
    DanceLesson(
      id: 'd2',
      title: 'Gerak Dasar Tari Remo',
      province: 'Jawa Timur',
      level: 'Menengah',
      sessions: 5,
      duration: '35 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80',
    ),
    DanceLesson(
      id: 'd3',
      title: 'Ketukan Cepat Tari Saman',
      province: 'Aceh',
      level: 'Menengah',
      sessions: 6,
      duration: '40 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80',
    ),
    DanceLesson(
      id: 'd4',
      title: 'Langkah Tari Piring',
      province: 'Sumatera Barat',
      level: 'Tingkat Dasar',
      sessions: 4,
      duration: '20 mnt',
      imageUrl: 'https://images.unsplash.com/photo-1513415277900-a62401e19be4?w=800&q=80',
    ),
  ];

  static const List<CultureArchive> archives = [
    CultureArchive(
      id: 'a1',
      title: 'Filosofi Gerak & Harmoni Tari Saman',
      province: 'Aceh',
      category: 'Arsip Tari',
      readTime: '4 mnt baca',
      imageUrl: 'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=600&q=80',
    ),
    CultureArchive(
      id: 'a2',
      title: 'Sejarah & Topeng Reog Ponorogo',
      province: 'Jawa Timur',
      category: 'Cerita Rakyat',
      readTime: '6 mnt baca',
      imageUrl: 'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=600&q=80',
    ),
    CultureArchive(
      id: 'a3',
      title: 'Tabuh Gamelan Gong Kebyar Bali',
      province: 'Bali',
      category: 'Swara & Musik',
      readTime: '5 mnt baca',
      imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=600&q=80',
    ),
    CultureArchive(
      id: 'a4',
      title: 'Irama Tifa dalam Upacara Adat',
      province: 'Papua',
      category: 'Swara & Musik',
      readTime: '4 mnt baca',
      imageUrl: 'https://images.unsplash.com/photo-1513415277900-a62401e19be4?w=600&q=80',
    ),
  ];
}