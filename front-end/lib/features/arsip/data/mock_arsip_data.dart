class ArsipItem {
  final String id;
  final String title;
  final String subtitle;
  final String province;
  final String category; // 'Cerita Rakyat', 'Sejarah Tari', 'Swara & Musik'
  final String readTime;
  final String instrumentName;
  final String instrumentDuration;
  final String quote;
  final List<String> paragraphs;
  final String imageUrl;

  const ArsipItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.province,
    required this.category,
    required this.readTime,
    required this.instrumentName,
    required this.instrumentDuration,
    required this.quote,
    required this.paragraphs,
    required this.imageUrl,
  });
}

class MockArsipData {
  static const List<String> categories = [
    'Semua',
    'Cerita Rakyat',
    'Sejarah Tari',
    'Swara & Musik',
  ];

  static const List<ArsipItem> items = [
    ArsipItem(
      id: 'ar1',
      title: 'Filosofi Gerak & Harmoni Tari Saman',
      subtitle: 'Bagaimana tepukan dada dan syair Gayo menyatukan irama kolektif tanpa alat musik.',
      province: 'Aceh',
      category: 'Sejarah Tari',
      readTime: '4 mnt baca',
      instrumentName: 'Syair & Tepukan Saman Gayo',
      instrumentDuration: '01:45',
      quote: 'Dalam Saman, tubuh penari adalah instrumen itu sendiri—suara dan gerak lahir dari satu napas yang sama.',
      paragraphs: [
        'Tari Saman berasal dari dataran tinggi Gayo, Aceh Tenggara, yang awalnya dikembangkan oleh Syekh Saman sebagai media dakwah dan silaturahmi masyarakat.',
        'Keunikan utama tarian ini terletak pada ketiadaan alat musik pengiring eksternal. Seluruh dinamika tempo—dari lambat hingga sangat cepat—dikendalikan oleh syair Syekh dan suara perkusi alami dari tepukan tangan ke dada serta paha para penari.',
        'Formasi duduk berbanjar rapat melambangkan kebersamaan, kesetaraan, dan kepercayaan penuh antaranggota masyarakat dalam menjaga harmoni sosial.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1518548419970-58e3b4079ab2?w=800&q=80',
    ),
    ArsipItem(
      id: 'ar2',
      title: 'Legenda Klono Sewandono & Reog Ponorogo',
      subtitle: 'Kisah perjalanan spiritual dan ketangguhan di balik topeng Dadak Merak.',
      province: 'Jawa Timur',
      category: 'Cerita Rakyat',
      readTime: '6 mnt baca',
      instrumentName: 'Tabuh Kenong & Terompet Reog',
      instrumentDuration: '02:15',
      quote: 'Topeng Singa Barong bukan sekadar beban fisik, melainkan simbol pengendalian ego manusia.',
      paragraphs: [
        'Reog Ponorogo berakar dari kisah perjalanan Raja Klono Sewandono dari Kerajaan Bantarangin yang meminang Putri Sanggalangit dari Kediri.',
        'Dalam perjalanan tersebut, rombongan kerajaan dihadang oleh penguasa hutan yang berwujud singa berkepala burung merak, Singa Barong. Pertarungan epik itu kemudian diabadikan dalam wujud topeng Dadak Merak yang beratnya mencapai puluhan kilogram.',
        'Setiap elemen penari—mulai dari Jathilan, Warok, Bujang Ganong, hingga Pembarong—mewakili keseimbangan antara kekuatan raga, kelincahan, dan kebijaksanaan batin.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1555400038-63f5ba517a47?w=800&q=80',
    ),
    ArsipItem(
      id: 'ar3',
      title: 'Gamelan Gong Kebyar & Dinamika Pendet',
      subtitle: 'Ledakan irama cepat Bali yang mengiringi tarian penyambutan sakral.',
      province: 'Bali',
      category: 'Swara & Musik',
      readTime: '5 mnt baca',
      instrumentName: 'Gamelan Gong Kebyar (Pendet)',
      instrumentDuration: '02:30',
      quote: 'Setiap lirikan seledet penari Pendet mengunci aksen pukulan kendang dan ceng-ceng.',
      paragraphs: [
        'Tari Pendet pada mulanya merupakan tari pemujaan yang dibawakan di halaman pura sebagai wujud rasa syukur menyambut turunnya para dewata ke dunia.',
        'Pada pertengahan abad ke-20, para seniman Bali mengadaptasinya menjadi tarian penyambutan terbuka dengan iringan Gong Kebyar yang lincah dan penuh perubahan tempo mendadak.',
        'Bokor berisi bunga warna-warni yang dibawa penari melambangkan ketulusan hati dan penghormatan kepada setiap tamu yang hadir.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800&q=80',
    ),
  ];
}