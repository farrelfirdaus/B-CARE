/// Model data untuk jenis pengobatan / treatment kanker payudara
class TreatmentModel {
  final String id;
  final String title;
  final String fullTitle;
  final String iconAsset;
  final String description;

  const TreatmentModel({
    required this.id,
    required this.title,
    required this.fullTitle,
    required this.iconAsset,
    required this.description,
  });
}

/// Daftar data macam-macam pengobatan kanker payudara
const List<TreatmentModel> treatmentList = [
  TreatmentModel(
    id: 'operasi',
    title: 'Operasi',
    fullTitle: 'Operasi/Pembedahan',
    iconAsset: 'assets/images/treatment_operasi.jpeg',
    description:
        'Operasi/pembedahan pada kanker payudara merupakan terapi lokal atau pengobatan langsung yang dilakukan untuk mengangkat kanker/tumor terkait. Pada tindakan ini ada dua pilihan:\n\n1.) Lumpektomi; Hanya mengangkat benjolan tumor beserta sedikit jaringan sehat di sekitarnya (sebagian payudara tetap dipertahankan).\n\n2.) Mastektomi: Mengangkat seluruh jaringan payudara.',
  ),
  TreatmentModel(
    id: 'obat',
    title: 'Terapi obat',
    fullTitle: 'Terapi obat',
    iconAsset: 'assets/images/treatment_obat.jpeg',
    description:
        'Merupakan jenis terapi sistemik yaitu obat bekerja melalui aliran darah untuk menyerang sel-sel kanker secara spesifik yaitu dengan memberikan obat khusus yang dirancang untuk mengenali dan menyerang protein atau gen spesifik yang membuat sel kanker tumbuh cepat (seperti protein HER2). Karena obat ini menargetkan molekul khusus pada sel kanker, efek merusak pada sel tubuh yang sehat relatif lebih sedikit dibanding kemoterapi. Obat diberikan lewat infus atau tablet minum.',
  ),
  TreatmentModel(
    id: 'radiologi',
    title: 'Radiologi',
    fullTitle: 'Radiologi',
    iconAsset: 'assets/images/treatment_radiologi.jpeg',
    description:
        'Merupakan jenis terapi lokal yaitu radiasi. Bekerja secara khusus pada area tubuh tertentu tempat tumor atau bekas lokasi kanker berada. Pengobatan ini dilakukan dengan menggunakan sinar-X atau pancaran energi tinggi untuk merusak materi genetik sel kanker sehingga sel tersebut tidak dapat tumbuh dan membelah lagi. Karena radiasi diarahkan secara presisi ke area yang bermasalah, efeknya lebih terfokus pada jaringan sekitar dada atau ketiak tanpa memengaruhi seluruh tubuh secara sistemik. Radiasi diberikan melalui mesin luar yang memancarkan sinar ke area target (external beam radiation) secara berkala.',
  ),
  TreatmentModel(
    id: 'kemoterapi',
    title: 'Kemoterapi',
    fullTitle: 'Kemoterapi',
    iconAsset: 'assets/images/treatment_kemoterapi.jpeg',
    description:
        'Merupakan jenis terapi sistemik yaitu obat bekerja melalui aliran darah ke seluruh tubuh untuk menyerang sel-sel yang tumbuh dan membelah dengan cepat. Pengobatan ini dilakukan dengan memberikan obat kimia khusus untuk membunuh sel kanker di payudara maupun sel kanker yang menyebar ke bagian tubuh lain. Obat diberikan secara berkala melalui infus atau tablet minum.',
  ),
  TreatmentModel(
    id: 'hormon',
    title: 'Terapi hormon',
    fullTitle: 'Terapi hormon',
    iconAsset: 'assets/images/treatment_hormon.jpeg',
    description:
        'Merupakan jenis terapi sistemik yaitu obat bekerja melalui aliran darah untuk menghentikan atau memblokir hormon alami (seperti estrogen) yang digunakan sel kanker untuk tumbuh. Pengobatan ini dilakukan khusus bagi penderita dengan jenis kanker yang peka terhadap hormon, sehingga sel kanker kekurangan "bahan bakar" dan berhenti berkembang. Obat diberikan secara rutin dalam jangka panjang melalui tablet minum atau suntikan.',
  ),
];
