/// Model data untuk tingkat stadium kanker payudara
class StadiumModel {
  final int stageIndex;
  final String romanNumeral;
  final String pillLabel;
  final String headerTitle;
  final String nameTitle;
  final String subtitle;
  final String imageAsset;
  final String description;

  const StadiumModel({
    required this.stageIndex,
    required this.romanNumeral,
    required this.pillLabel,
    required this.headerTitle,
    required this.nameTitle,
    required this.subtitle,
    required this.imageAsset,
    required this.description,
  });
}

/// Daftar data seluruh stadium kanker payudara (0 - IV)
const List<StadiumModel> stadiumList = [
  StadiumModel(
    stageIndex: 0,
    romanNumeral: '0',
    pillLabel: 'STADIUM 0',
    headerTitle: 'Kanker payudara stadium 0',
    nameTitle: 'STADIUM 0',
    subtitle: '(Kanker Non-Invasif / In Situ)',
    imageAsset: 'assets/images/stadium_0.png',
    description:
        'Pada tahap ini, sel-sel abnormal baru terbentuk dan masih terbatas di dalam saluran susu (Ductal Carcinoma In Situ / DCIS). Sel abnormal tersebut belum menembus dinding saluran dan belum menginvasi jaringan sehat di sekitarnya.\n\nKarakteristik: Belum terdapat benjolan yang dapat teraba secara fisik. Umumnya baru terdeteksi melalui pemeriksaan penunjang seperti mammografi.\n\nPrognosis: Tingkat keberhasilan penanganan sangat tinggi (mendekati 100%) karena kanker belum menyebar.',
  ),
  StadiumModel(
    stageIndex: 1,
    romanNumeral: 'I',
    pillLabel: 'STADIUM I',
    headerTitle: 'Kanker payudara stadium I',
    nameTitle: 'STADIUM I',
    subtitle: '(Kanker Invasif Tahap Awal)',
    imageAsset: 'assets/images/stadium_1.png',
    description:
        'Sel kanker telah mulai menembus dinding saluran dan menginvasi jaringan payudara di sekitarnya, namun ukurannya masih sangat terbatas.\n\nStadium IA: Ukuran tumor masih kecil (kurang dari 2 cm) dan belum menyebar ke kelenjar getah bening.\n\nStadium IB: Ukuran tumor kurang dari 2 cm (atau belum terlihat jelas), namun telah ditemukan sebaran sel kanker berskala sangat kecil (mikrometastasis) pada kelenjar getah bening ketiak.',
  ),
  StadiumModel(
    stageIndex: 2,
    romanNumeral: 'II',
    pillLabel: 'STADIUM II',
    headerTitle: 'Kanker payudara stadium II',
    nameTitle: 'STADIUM II',
    subtitle: '(Kanker Invasif Tahap Menengah)',
    imageAsset: 'assets/images/stadium_2.png',
    description:
        'Ukuran tumor bertambah besar atau sel kanker mulai melibatkan beberapa kelenjar getah bening di sekitar ketiak.\n\nStadium IIA: Tumor berukuran 2-5 cm tanpa penyebaran ke kelenjar getah bening, atau tumor berukuran kurang dari 2 cm namun telah menyebar ke 1-3 kelenjar getah bening ketiak.\n\nStadium IIB: Tumor berukuran 2-5 cm dan telah menyebar ke 1-3 kelenjar getah bening ketiak, atau tumor berukuran lebih dari 5 cm namun belum menyebar ke kelenjar getah bening.',
  ),
  StadiumModel(
    stageIndex: 3,
    romanNumeral: 'III',
    pillLabel: 'STADIUM III',
    headerTitle: 'Kanker payudara stadium III',
    nameTitle: 'STADIUM III',
    subtitle: '(Kanker Lanjut Lokal / Locally Advanced)',
    imageAsset: 'assets/images/stadium_3.png',
    description:
        'Perkembangan kanker makin agresif di area payudara dan jaringan sekitarnya, tetapi belum menyebar ke organ tubuh yang jauh.\n\nStadium IIIA: Tumor (ukuran berapa saja) telah menyebar ke 4-9 kelenjar getah bening di area ketiak atau sekitar tulang dada.\n\nStadium IIIB: Tumor telah menginvasi dinding dada atau kulit payudara (ditandai dengan munculnya luka terbuka, pembengkakan, atau perubahan tekstur kulit menyerupai kulit jeruk).\n\nStadium IIIC: Kanker telah menyebar luas ke 10 atau lebih kelenjar getah bening di ketiak, area di atas/bawah tulang selangka, atau dekat tulang dada.',
  ),
  StadiumModel(
    stageIndex: 4,
    romanNumeral: 'IV',
    pillLabel: 'STADIUM IV',
    headerTitle: 'Kanker payudara stadium IV',
    nameTitle: 'STADIUM IV',
    subtitle: '(Kanker Lanjut / Metastasis)',
    imageAsset: 'assets/images/stadium_4.png',
    description:
        'Pada tahap ini sel kanker telah terlepas dari jaringan payudara dan menyebar (metastasis) melalui aliran darah atau sistem limfatik ke organ tubuh lain yang jauh.\n\nOrgan Target Penyebaran: Paling sering ditemukan pada tulang, paru-paru, hati, atau otak.\n\nFokus Penanganan: Pengobatan difokuskan pada terapi sistemik (seperti kemoterapi, terapi target, atau terapi hormon) guna menekan laju pertumbuhan kanker, meredakan gejala, serta mempertahankan kualitas hidup pasien.',
  ),
];
