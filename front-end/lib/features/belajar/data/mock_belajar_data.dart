class DanceStep {
  final int number;
  final String title;
  final String duration;
  final String focusNote;
  final bool isCompleted;

  const DanceStep({
    required this.number,
    required this.title,
    required this.duration,
    required this.focusNote,
    this.isCompleted = false,
  });
}

class DanceModule {
  final String id;
  final String title;
  final String province;
  final String level;
  final String totalDuration;
  final double progress;
  final int bpm;
  final String imageUrl;
  final List<DanceStep> steps;

  const DanceModule({
    required this.id,
    required this.title,
    required this.province,
    required this.level,
    required this.totalDuration,
    required this.progress,
    required this.bpm,
    required this.imageUrl,
    required this.steps,
  });
}

class MockBelajarData {
  static const List<String> levels = [
    'Semua',
    'Tingkat Dasar',
    'Menengah',
    'Mahir',
  ];

  static const List<DanceModule> modules = [
    DanceModule(
      id: 'm1',
      title: 'Tari Pendet',
      province: 'Bali',
      level: 'Tingkat Dasar',
      totalDuration: '25 mnt',
      progress: 0.75,
      bpm: 96,
      imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800&q=80',
      steps: [
        DanceStep(
          number: 1,
          title: 'Sikap Dasar Agem Kanan & Kiri',
          duration: '05:20',
          focusNote: 'Jaga posisi bahu tetap terbuka dan lutut sedikit ditekuk.',
          isCompleted: true,
        ),
        DanceStep(
          number: 2,
          title: 'Ngegol & Gerakan Tangan Ngukel',
          duration: '06:45',
          focusNote: 'Putar pergelangan tangan selaras dengan ketukan kendang.',
          isCompleted: true,
        ),
        DanceStep(
          number: 3,
          title: 'Seledet (Gerakan Mata) & Ekspresi',
          duration: '06:10',
          focusNote: 'Lakukan lirikan tajam pada hitungan ke-4 dan ke-8.',
          isCompleted: true,
        ),
        DanceStep(
          number: 4,
          title: 'Rangkaian Tabur Bunga Penutup',
          duration: '06:45',
          focusNote: 'Gabungkan seluruh rangkaian dengan iringan gamelan penuh.',
          isCompleted: false,
        ),
      ],
    ),
    DanceModule(
      id: 'm2',
      title: 'Tari Remo',
      province: 'Jawa Timur',
      level: 'Menengah',
      totalDuration: '35 mnt',
      progress: 0.40,
      bpm: 112,
      imageUrl: 'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80',
      steps: [
        DanceStep(
          number: 1,
          title: 'Tanjak & Hentakan Gongseng',
          duration: '08:15',
          focusNote: 'Hentakkan kaki kanan dengan tegas untuk membunyikan lonceng.',
          isCompleted: true,
        ),
        DanceStep(
          number: 2,
          title: 'Gedrug & Kebasan Sampur',
          duration: '09:30',
          focusNote: 'Tepis selendang dengan pergelangan tangan secara dinamis.',
          isCompleted: false,
        ),
        DanceStep(
          number: 3,
          title: 'Langkah Srisig & Putaran Badan',
          duration: '08:45',
          focusNote: 'Jaga keseimbangan tubuh bagian atas saat melangkah cepat.',
          isCompleted: false,
        ),
      ],
    ),
    DanceModule(
      id: 'm3',
      title: 'Tari Saman',
      province: 'Aceh',
      level: 'Mahir',
      totalDuration: '40 mnt',
      progress: 0.0,
      bpm: 128,
      imageUrl: 'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80',
      steps: [
        DanceStep(
          number: 1,
          title: 'Duduk Bersimpuh & Salam Pembuka',
          duration: '07:00',
          focusNote: 'Tegakkan punggung dan rapatkan bahu untuk kekompakan formasi.',
          isCompleted: false,
        ),
        DanceStep(
          number: 2,
          title: 'Tepuk Dada & Paha (Tempo Sedang)',
          duration: '11:20',
          focusNote: 'Pastikan suara tepukan terdengar serempak dan jelas.',
          isCompleted: false,
        ),
        DanceStep(
          number: 3,
          title: 'Guncang & Gerakan Gelombang Cepat',
          duration: '12:40',
          focusNote: 'Ikuti perubahan tempo syair secara presisi.',
          isCompleted: false,
        ),
      ],
    ),
  ];
}