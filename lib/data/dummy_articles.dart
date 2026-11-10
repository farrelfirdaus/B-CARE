import '../models/article.dart';

/// Daftar kategori artikel kesehatan B-CARE
const List<String> articleCategories = [
  'Semua',
  'Ilmiah Populer',
  'Pencegahan',
  'SADARI',
  'Mitos & Fakta',
  'Gaya Hidup',
  'Nutrisi',
];

/// Data 12 artikel kesehatan lokal B-CARE yang siap dihubungkan ke API
final List<Article> dummyArticles = [
  // 12. Nutrisi Seimbang (4 November 2026) - Artikel Terbaru (Featured bila kategori Semua)
  Article(
    id: 'art-012',
    title: 'Nutrisi Seimbang untuk Kesehatan Payudara',
    category: 'Nutrisi',
    imageUrl: 'https://picsum.photos/seed/healthy_nutrition/800/450',
    publishedAt: DateTime(2026, 11, 4, 15, 25),
    readMinutes: 5,
    summary:
        'Pola makan bergizi seimbang dengan memperbanyak sayur, buah, serat, dan lemak baik berperan penting dalam menjaga daya tahan tubuh dan kebugaran jaringan payudara.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Makanan yang kita konsumsi sehari-hari bukan hanya menjadi sumber energi, melainkan juga fondasi utama pembentukan sel-sel tubuh yang sehat. Dalam menjaga kesehatan payudara, pola makan kaya nutrisi dapat membantu mengoptimalkan kerja sistem imun dan mengontrol peradangan alami di dalam tubuh.',
          'Banyak informasi yang mengklaim adanya "superfood" ajaib pencegah kanker. Namun secara medis, kunci sebenarnya terletak pada keberagaman pangan dan konsistensi pola makan sehat jangka panjang, bukan mengandalkan satu jenis makanan tertentu.',
        ],
      ),
      ArticleSection(
        heading: 'Piring Makan Seimbang: Sayur, Buah, dan Serat Utuh',
        paragraphs: [
          'Mengisi setengah piring makan dengan aneka sayuran hijau dan buah-buahan berwarna-warni memberikan pasokan antioksidan alami, vitamin, serta mineral penting. Senyawa fitonutrien dalam brokoli, wortel, bayam, dan beri membantu melindungi sel tubuh dari kerusakan akibat radikal bebas.',
          'Selain itu, perbanyak konsumsi serat dari biji-bijian utuh seperti beras merah, oat, dan kacang-kacangan. Serat pangan yang cukup terbukti membantu menjaga keseimbangan metabolisme hormon estrogen alami di dalam tubuh.',
        ],
      ),
      ArticleSection(
        heading: 'Pilihan Lemak Baik dan Sumber Protein',
        paragraphs: [
          'Tidak semua lemak buruk bagi tubuh. Lemak tidak jenuh dari ikan berlemak seperti salmon atau kembung, alpukat, dan minyak zaitun justru kaya asam lemak omega-3 yang bersifat antiinflamasi.',
          'Untuk sumber protein, kombinasikan protein hewani rendah lemak seperti dada ayam tanpa kulit atau telur dengan protein nabati seperti tempe, tahu, dan edamame. Konsumsi kedelai dalam bentuk makanan utuh terbukti aman dan bermanfaat bagi kesehatan wanita.',
        ],
      ),
      ArticleSection(
        heading: 'Batasi Makanan Olahan dan Minuman Berpemanis',
        paragraphs: [
          'Sebaiknya batasi konsumsi daging olahan berpengawet, makanan cepat saji tinggi lemak trans, serta minuman dengan kadar gula tambahan yang tinggi. Kebiasaan mengonsumsi gula berlebih dapat memicu resistensi insulin dan kenaikan berat badan berlebih yang menjadi faktor risiko gangguan hormonal.',
          'Penting diingat bahwa pola makan sehat adalah bentuk perlindungan diri, namun tidak dapat menggantikan pemeriksaan rutin. Apabila kamu memiliki kondisi medis khusus, selalu konsultasikan perencanaan nutrisi dengan dokter atau ahli gizi.',
        ],
      ),
    ],
  ),

  // 11. Gaya Hidup Sehat (25 Oktober 2026)
  Article(
    id: 'art-011',
    title: 'Gaya Hidup Sehat untuk Menurunkan Risiko Kanker Payudara',
    category: 'Gaya Hidup',
    imageUrl: 'assets/images/artikel_duduk_lama.png',
    publishedAt: DateTime(2026, 10, 25, 7, 40),
    readMinutes: 4,
    summary:
        'Langkah nyata memulai kebiasaan aktif bergerak, menjaga berat badan ideal, tidur berkualitas, dan mengelola stres harian demi menurunkan faktor risiko kanker payudara.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Kesehatan jangka panjang dibangun dari serangkaian keputusan kecil yang kita ambil setiap hari. Menerapkan gaya hidup sehat bukan berarti harus melakukan perubahan drastis dalam semalam, melainkan membangun kebiasaan baik yang berkelanjutan untuk menjaga keseimbangan hormon dan daya tahan tubuh.',
          'Berbagai studi kesehatan masyarakat menunjukkan bahwa gaya hidup aktif dapat membantu menurunkan risiko berbagai penyakit tidak menular, termasuk kanker payudara, terutama pada masa pascamenopause.',
        ],
      ),
      ArticleSection(
        heading: 'Aktif Bergerak dan Berolahraga Rutin',
        paragraphs: [
          'Organisasi kesehatan dunia merekomendasikan aktivitas fisik intensitas sedang setidaknya 150 menit per minggu, atau sekitar 30 menit sehari selama lima hari. Kamu bisa memilih aktivitas yang menyenangkan seperti jalan cepat, bersepeda santai, berenang, atau senam aerobik.',
          'Olahraga teratur membantu membakar kalori berlebih, menurunkan kadar estrogen yang tidak terikat dalam darah, dan memperbaiki sensitivitas insulin. Hindari kebiasaan duduk berjam-jam tanpa jeda; luangkan waktu untuk peregangan ringan setiap 60 menit bekerja.',
        ],
      ),
      ArticleSection(
        heading: 'Menjaga Berat Badan Stabil dan Menghindari Rokok',
        paragraphs: [
          'Jaringan lemak, terutama di area perut, memproduksi enzim aromatase yang dapat meningkatkan produksi hormon estrogen. Menjaga indeks massa tubuh (IMT) dalam rentang ideal terbukti menjadi salah satu pelindung alami terkuat.',
          'Selain itu, hindari paparan asap rokok dan batasi atau hindari konsumsi minuman beralkohol. Alkohol dapat mengganggu kemampuan hati dalam memetabolisme hormon serta memicu kerusakan seluler.',
        ],
      ),
      ArticleSection(
        heading: 'Kualitas Tidur dan Manajemen Stres',
        paragraphs: [
          'Tidur malam yang cukup selama 7 hingga 8 jam memberi kesempatan bagi tubuh untuk melakukan regenerasi sel dan mengatur ritme sirkadian. Kurang tidur kronis dapat menekan produksi melatonin, hormon alami yang membantu menjaga sistem imun.',
          'Kelola stres harian melalui teknik relaksasi, meditasi, beribadah, atau meluangkan waktu untuk hobi. Mengelola pikiran dengan baik membuat tubuh terhindar dari peradangan berkepanjangan akibat hormon stres kortisol.',
        ],
      ),
    ],
  ),

  // 10. Mengenal Stadium dan Jenis Kanker Payudara (16 Oktober 2026)
  Article(
    id: 'art-010',
    title: 'Mengenal Stadium dan Jenis Kanker Payudara',
    category: 'Ilmiah Populer',
    imageUrl: 'assets/images/artikel_stadium_kanker.png',
    publishedAt: DateTime(2026, 10, 16, 9, 30),
    readMinutes: 5,
    summary:
        'Memahami arti stadium penyakit serta karakteristik subtipe kanker payudara untuk membantu pasien dan keluarga berdiskusi lebih terarah dengan tim medis.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Mendengar istilah stadium kanker sering kali menimbulkan rasa cemas dan ketakutan mendalam. Padahal, penentuan stadium dan subtipe kanker adalah langkah ilmiah yang sangat penting bagi dokter untuk menentukan strategi penanganan yang paling tepat, terarah, dan efektif bagi setiap individu.',
          'Setiap kasus kanker payudara memiliki sifat biologis yang unik. Dua orang dengan stadium yang sama mungkin menerima terapi yang berbeda karena karakteristik sel kanker mereka tidak sama.',
        ],
      ),
      ArticleSection(
        heading: 'Bagaimana Stadium Kanker Payudara Ditentukan?',
        paragraphs: [
          'Secara medis, stadium kanker payudara ditentukan berdasarkan sistem TNM: ukuran tumor primer (T), keterlibatan kelenjar getah bening di sekitar ketiak (N), serta ada atau tidaknya penyebaran ke organ tubuh lain yang jauh (M).',
          'Stadium 0 menandakan sel abnormal masih terkurung di dalam saluran payudara (non-invasif). Stadium I dan II adalah tahap awal di mana ukuran tumor masih relatif kecil dan penyebaran kelenjar minimal. Pada stadium III, tumor berukuran lebih besar atau sudah melibatkan lebih banyak kelenjar getah bening, sedangkan stadium IV menunjukkan penyebaran ke organ lain seperti paru atau tulang.',
        ],
      ),
      ArticleSection(
        heading: 'Mengenal Karakteristik Subtipe Biologis',
        paragraphs: [
          'Melalui pemeriksaan imunohistokimia (IHK) dari sampel jaringan biopsi, dokter akan memeriksa keberadaan reseptor hormon (ER dan PR) serta protein HER2. Kanker dengan reseptor hormon positif umumnya merespons baik terhadap terapi hormonal.',
          'Sedangkan kanker dengan HER2 positif dapat ditargetkan dengan obat terapi target modern. Subtipe triple-negative, yang tidak memiliki ketiga penanda tersebut, biasanya memerlukan penanganan kemoterapi terencana yang kini terus berkembang pesat.',
        ],
      ),
      ArticleSection(
        heading: 'Deteksi Dini Memberi Pilihan Penanganan Terbaik',
        paragraphs: [
          'Semakin dini kanker payudara terdeteksi, semakin banyak opsi terapi konservatif yang dapat dipilih, seperti operasi lumpektomi yang mempertahankan payudara, serta tingkat keberhasilan terapi yang jauh lebih tinggi.',
          'Jangan ragu untuk bertanya secara terbuka kepada dokter penanggung jawab mengenai rincian stadium dan rencana pengobatanmu. Pemahaman yang jernih akan memberikan ketenangan dalam menjalani setiap tahapan perawatan.',
        ],
      ),
    ],
  ),

  // 9. Riwayat Keluarga dan Gen BRCA (08 Oktober 2026)
  Article(
    id: 'art-009',
    title: 'Riwayat Keluarga dan Gen BRCA: Perlukah Konsultasi Genetik?',
    category: 'Ilmiah Populer',
    imageUrl: 'https://picsum.photos/seed/brca_genetics/800/450',
    publishedAt: DateTime(2026, 10, 8, 13, 50),
    readMinutes: 5,
    summary:
        'Penjelasan ilmiah seputar mutasi genetik BRCA1 dan BRCA2, faktor keturunan dalam keluarga, serta kapan sebaiknya kamu mempertimbangkan konsultasi genetik medis.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Ketika ada kerabat dekat seperti ibu, tante, atau nenek yang terdiagnosis kanker payudara, wajar jika rasa khawatir timbul mengenai risiko kesehatan diri sendiri. Namun, penting untuk mengetahui bahwa mayoritas kasus kanker payudara (sekitar 85-90%) bersifat sporadis atau tidak diturunkan secara genetik.',
          'Hanya sekitar 5 hingga 10 persen kasus yang berkaitan langsung dengan mutasi genetik bawaan yang diwariskan dari salah satu orang tua.',
        ],
      ),
      ArticleSection(
        heading: 'Peran Gen BRCA1 dan BRCA2',
        paragraphs: [
          'Setiap manusia sebenarnya memiliki gen BRCA1 dan BRCA2. Fungsi utama kedua gen ini adalah sebagai penekan tumor (tumor suppressor genes) yang bertugas memperbaiki kerusakan DNA seluler agar sel tidak membelah secara tidak terkendali.',
          'Apabila terjadi mutasi atau kelainan pada salah satu gen tersebut, kemampuan sel untuk memperbaiki DNA menjadi berkurang, sehingga risiko berkembangnya sel kanker pada payudara maupun indung telur (ovarium) menjadi lebih tinggi sepanjang hidup.',
        ],
      ),
      ArticleSection(
        heading: 'Siapa yang Memerlukan Konsultasi Genetik?',
        paragraphs: [
          'Konsultasi genetik biasanya disarankan bagi individu dengan riwayat keluarga yang kuat, antara lain: memiliki beberapa kerabat tingkat pertama (ibu, saudari, anak) yang terkena kanker payudara atau ovarium, ada anggota keluarga yang terdiagnosis di bawah usia 50 tahun, atau terdapat riwayat kanker payudara pada pria di dalam garis keturunan.',
          'Konselor genetik akan mengkaji silsilah kesehatan keluarga secara mendalam sebelum merekomendasikan tes darah genetik, serta membantu memahami implikasi hasil tes tersebut dengan tenang dan terencana.',
        ],
      ),
      ArticleSection(
        heading: 'Langkah Pencegahan yang Terarah',
        paragraphs: [
          'Mengetahui adanya riwayat keluarga bukan berarti vonis pasti terkena penyakit. Informasi ini justru menjadi panduan berharga bagi dokter untuk menyusun jadwal skrining lebih awal, misalnya memulai USG atau MRI payudara sebelum usia 40 tahun.',
          'Tetap tenang, perhatikan pola hidup sehat, dan lakukan pemeriksaan SADARI rutin sebagai langkah awal perlindungan diri sehari-hari.',
        ],
      ),
    ],
  ),

  // 8. Faktor Risiko yang Bisa dan Tidak Bisa Diubah (30 September 2026)
  Article(
    id: 'art-008',
    title: 'Faktor Risiko yang Bisa dan Tidak Bisa Kamu Ubah',
    category: 'Ilmiah Populer',
    imageUrl: 'https://picsum.photos/seed/risk_factors/800/450',
    publishedAt: DateTime(2026, 9, 30, 10, 5),
    readMinutes: 5,
    summary:
        'Memahami pembedaan penting antara faktor risiko bawaan biologis yang tidak dapat diubah dengan faktor gaya hidup harian yang berada dalam kendali kita.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Faktor risiko adalah kondisi atau karakteristik yang dapat meningkatkan kemungkinan seseorang mengalami suatu penyakit. Mengetahui faktor risiko kanker payudara bukan bertujuan untuk menakut-nakuti, melainkan memberi peta panduan agar kita bisa fokus pada hal-hal yang dapat kita kendalikan.',
          'Para pakar onkologi membagi faktor risiko menjadi dua kelompok besar: faktor non-modifiabel (tidak bisa diubah) dan faktor modifiabel (dapat diubah melalui perilaku dan gaya hidup).',
        ],
      ),
      ArticleSection(
        heading: 'Faktor yang Tidak Berada dalam Kendali Kita',
        paragraphs: [
          'Jenis kelamin perempuan adalah faktor risiko utama karena jaringan payudara perempuan peka terhadap hormon estrogen dan progesteron. Bertambahnya usia juga menjadi faktor alami, di mana sebagian besar kasus ditemukan pada usia di atas 40 tahun.',
          'Faktor biologis lainnya meliputi riwayat menstruasi dini (sebelum usia 12 tahun) atau menopause terlambat (setelah usia 55 tahun) yang memperpanjang paparan hormon, jaringan payudara yang sangat padat (dense breast), serta faktor genetik bawaan.',
        ],
      ),
      ArticleSection(
        heading: 'Faktor yang Berada dalam Kendali Kita',
        paragraphs: [
          'Kabar baiknya, terdapat banyak faktor penting yang dapat kita modifikasi. Menjaga berat badan tetap seimbang setelah masa menopause terbukti menurunkan risiko karena jaringan lemak berlebih memproduksi estrogen tambahan.',
          'Rutin berolahraga, memilih pola makan rendah lemak jenuh dan tinggi serat, menyusui bayi jika memiliki kesempatan, serta membatasi konsumsi alkohol dan menghindari paparan asap rokok adalah langkah nyata yang berada di tangan kita.',
        ],
      ),
      ArticleSection(
        heading: 'Sikap Bijak Menghadapi Faktor Risiko',
        paragraphs: [
          'Memiliki beberapa faktor risiko bukan jaminan pasti seseorang akan sakit, begitu pula sebaliknya, tidak memiliki faktor risiko bukan berarti boleh abai terhadap pemeriksaan. Jadikan pemahaman ini sebagai motivasi untuk rutin melakukan deteksi dini secara disiplin.',
        ],
      ),
    ],
  ),

  // 7. Pemeriksaan Payudara Klinis (20 September 2026)
  Article(
    id: 'art-007',
    title: 'Pemeriksaan Payudara Klinis: Apa yang Terjadi di Ruang Periksa?',
    category: 'Pencegahan',
    imageUrl: 'https://picsum.photos/seed/clinical_exam/800/450',
    publishedAt: DateTime(2026, 9, 20, 16, 10),
    readMinutes: 4,
    summary:
        'Panduan lengkap menjalani pemeriksaan payudara klinis (SADANIS) oleh tenaga medis: prosedur pemeriksaan, pertanyaan dokter, dan persiapan sebelum datang.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Bagi sebagian wanita, membayangkan harus memeriksakan payudara ke dokter atau bidan dapat menimbulkan rasa canggung, malu, bahkan cemas. Padahal, Pemeriksaan Payudara Klinis (SADANIS) adalah prosedur medis standar yang aman, nyaman, dan sangat penting untuk deteksi dini.',
          'Mengetahui apa yang akan terjadi di ruang periksa dapat membantu meredakan kegelisahan dan membuatmu merasa lebih siap saat menjalani pemeriksaan.',
        ],
      ),
      ArticleSection(
        heading: 'Wawancara Medis Awal (Anamnesis)',
        paragraphs: [
          'Pemeriksaan selalu diawali dengan percakapan ramah dan profesional. Tenaga medis akan menanyakan riwayat siklus menstruasi, kehamilan atau menyusui, obat atau kontrasepsi hormonal yang sedang dikonsumsi, riwayat penyakit keluarga, serta apakah ada keluhan seperti nyeri atau benjolan.',
          'Jawablah apa adanya. Semua informasi yang kamu sampaikan bersifat rahasia medis dan sangat berguna untuk menilai profil kesehatanmu secara menyeluruh.',
        ],
      ),
      ArticleSection(
        heading: 'Tahap Inspeksi Visual dan Perabaan Klinis',
        paragraphs: [
          'Kamu akan dipersilakan membuka pakaian bagian atas di area tertutup dan mengenakan kain penutup khusus. Tenaga medis akan melihat kesimetrisan bentuk payudara, warna kulit, dan kontur puting saat lengan berada di samping tubuh maupun terangkat ke atas.',
          'Selanjutnya, dalam posisi berbaring santai, dokter atau bidan akan meraba seluruh area payudara, dari tulang selangka hingga batas bawah payudara, serta kelenjar getah bening di ketiak dan leher dengan tekanan bertahap yang lembut namun teliti.',
        ],
      ),
      ArticleSection(
        heading: 'Tips Menyiapkan Diri Sebelum Pemeriksaan',
        paragraphs: [
          'Kenakan pakaian two-piece (atasan terpisah dari bawahan) agar lebih praktis. Waktu paling ideal untuk datang adalah sekitar satu minggu setelah hari pertama haid, saat jaringan payudara tidak sedang membengkak atau nyeri.',
          'Jika dokter menemukan area yang memerlukan konfirmasi, jangan panik. Pemeriksaan penunjang seperti USG payudara sering kali direkomendasikan untuk memastikan kondisi jaringan secara lebih detail.',
        ],
      ),
    ],
  ),

  // 6. Mamografi dan USG Payudara (12 September 2026)
  Article(
    id: 'art-006',
    title: 'Mamografi dan USG Payudara: Kapan Waktu yang Tepat untuk Skrining?',
    category: 'Pencegahan',
    imageUrl: 'https://picsum.photos/seed/mammography_usg/800/450',
    publishedAt: DateTime(2026, 9, 12, 8, 45),
    readMinutes: 4,
    summary:
        'Ketahui perbedaan fungsi USG payudara dan mamografi, kelebihan masing-masing teknologi pencitraan, serta usia yang tepat untuk memulainya.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Dalam dunia deteksi dini kanker payudara, teknologi pencitraan medis memegang peran kunci untuk menemukan kelainan jauh sebelum benjolan dapat teraba oleh tangan. Dua metode yang paling sering digunakan adalah ultrasonografi (USG) dan mamografi.',
          'Meskipun sama-sama bertujuan memeriksa payudara, kedua alat ini menggunakan teknologi yang berbeda dan saling melengkapi satu sama lain.',
        ],
      ),
      ArticleSection(
        heading: 'USG Payudara: Pilihan Tepat untuk Usia Muda',
        paragraphs: [
          'USG payudara memanfaatkan gelombang suara frekuensi tinggi tanpa radiasi. Metode ini sangat ideal bagi wanita berusia di bawah 40 tahun yang umumnya memiliki jaringan payudara lebih padat (glandular).',
          'USG sangat efektif membedakan apakah suatu benjolan berisi cairan (seperti kista jinak) atau merupakan massa padat yang memerlukan evaluasi lebih lanjut. Prosedurnya cepat, tidak menimbulkan rasa sakit, dan aman untuk wanita hamil.',
        ],
      ),
      ArticleSection(
        heading: 'Mamografi: Standar Emas untuk Wanita 40 Tahun ke Atas',
        paragraphs: [
          'Mamografi menggunakan sinar-X dosis rendah untuk memotret jaringan payudara dari beberapa sudut. Pemeriksaan ini sangat unggul dalam mendeteksi mikrokalsifikasi, yaitu bintik-bintik kalsium halus yang sering kali merupakan tanda paling awal dari perubahan sel sebelum terbentuk benjolan.',
          'Pada wanita berusia 40 tahun ke atas, jaringan payudara mulai bertransisi menjadi lebih banyak jaringan lemak, sehingga hasil pencitraan mamografi menjadi sangat jelas dan akurat.',
        ],
      ),
      ArticleSection(
        heading: 'Kapan Sebaiknya Memulai?',
        paragraphs: [
          'Secara umum, wanita dengan risiko standar dianjurkan melakukan mamografi rutin setiap 1-2 tahun sekali mulai usia 40 tahun. Bagi wanita usia 20-30 tahun, USG payudara dapat dilakukan sesuai rekomendasi dokter jika terdapat keluhan atau riwayat keluarga.',
          'Konsultasikan riwayat kesehatan pribadimu ke dokter untuk mendapatkan jadwal skrining yang paling sesuai dengan profil risikomu.',
        ],
      ),
    ],
  ),

  // 5. Mitos dan Fakta Seputar Kanker Payudara (05 September 2026)
  Article(
    id: 'art-005',
    title: 'Mitos dan Fakta Seputar Kanker Payudara yang Perlu Kamu Tahu',
    category: 'Mitos & Fakta',
    imageUrl: 'https://picsum.photos/seed/myths_facts/800/450',
    publishedAt: DateTime(2026, 9, 5, 11, 20),
    readMinutes: 5,
    summary:
        'Meluruskan kesalahpahaman umum di masyarakat: dari isu bra berkawat, benjolan jinak, hingga anggapan bahwa kanker payudara hanya menyerang wanita.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Di era derasnya arus informasi digital, mitos dan mitos kesehatan seputar kanker payudara masih sangat sering beredar di grup percakapan keluarga maupun media sosial. Kesalahpahaman ini tidak jarang menimbulkan kepanikan yang tidak perlu atau justru menunda seseorang mencari bantuan medis.',
          'Mari kita luruskan beberapa mitos paling umum berdasarkan bukti ilmiah dan penjelasan medis yang terpercaya.',
        ],
      ),
      ArticleSection(
        heading: 'Mitos: Semua Benjolan pada Payudara Pasti Kanker',
        paragraphs: [
          'Faktanya, sebagian besar (sekitar 80 persen) benjolan yang ditemukan pada payudara wanita bersifat jinak (non-kanker). Benjolan tersebut sering kali berupa kista cairan, fibroadenoma (tumor jinak jaringan ikat), atau perubahan hormonal fibrokistik.',
          'Meski demikian, setiap benjolan baru tetap wajib diperiksakan ke tenaga medis untuk memastikan sifatnya secara pasti melalui pemeriksaan fisik dan penunjang.',
        ],
      ),
      ArticleSection(
        heading: 'Mitos: Bra Berkawat dan Deodoran Menyebabkan Kanker',
        paragraphs: [
          'Isu bahwa kawat pada bra menekan kelenjar getah bening atau bahan kimia pada deodoran terserap dan memicu kanker telah dibantah oleh berbagai penelitian ilmiah berskala besar. Tidak ada bukti medis yang mengaitkan penggunaan bra berkawat maupun antiperspiran dengan risiko kanker payudara.',
          'Pilihlah bra yang nyaman dengan ukuran yang pas agar tidak menimbulkan nyeri punggung atau iritasi pada kulit.',
        ],
      ),
      ArticleSection(
        heading: 'Mitos: Kanker Payudara Hanya Menyerang Perempuan',
        paragraphs: [
          'Faktanya, pria juga memiliki sedikit jaringan payudara dan tetap bisa terkena kanker payudara, meskipun kejadiannya jauh lebih jarang (kurang dari 1 persen dari total kasus).',
          'Selain itu, ada anggapan bahwa tanpa riwayat keluarga, kita pasti aman. Faktanya, mayoritas pasien kanker payudara tidak memiliki riwayat penyakit ini dalam keluarga dekatnya. Oleh karena itu, skrining tetap penting bagi siapa saja.',
        ],
      ),
    ],
  ),

  // 4. Tanda dan Gejala yang Perlu Diwaspadai (28 Agustus 2026)
  Article(
    id: 'art-004',
    title: 'Tanda dan Gejala pada Payudara yang Perlu Diwaspadai',
    category: 'SADARI',
    imageUrl: 'https://picsum.photos/seed/breast_symptoms/800/450',
    publishedAt: DateTime(2026, 8, 28, 14, 30),
    readMinutes: 4,
    summary:
        'Kenali tanda fisik perubahan payudara yang memerlukan evaluasi dokter: benjolan baru, retraksi puting, cairan tidak wajar, hingga perubahan tekstur kulit.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Mengenal bentuk dan rasa normal payudara sendiri adalah langkah awal terbaik untuk mendeteksi adanya perubahan sejak dini. Sebagian besar kelainan payudara memang bukan kanker, namun memeriksakan setiap perubahan yang mencurigakan adalah tindakan bijak untuk keselamatan diri.',
          'Kanker payudara tahap awal sering kali tidak menimbulkan rasa sakit. Oleh karena itu, jangan menunggu sampai terasa nyeri untuk memeriksakan diri ke fasilitas kesehatan.',
        ],
      ),
      ArticleSection(
        heading: 'Perubahan Bentuk, Ukuran, dan Benjolan Baru',
        paragraphs: [
          'Waspadai munculnya benjolan baru atau penebalan jaringan di area payudara maupun ketiak yang terasa berbeda dari jaringan di sekitarnya. Benjolan kanker umumnya terasa padat, keras, dan tidak bergeser saat ditekan, meski bisa juga terasa berbeda pada setiap orang.',
          'Perhatikan pula apakah ada perubahan asimetris yang mendadak pada ukuran atau kontur payudara yang tidak terkait dengan siklus haid bulanan.',
        ],
      ),
      ArticleSection(
        heading: 'Perubahan pada Puting dan Kulit Payudara',
        paragraphs: [
          'Tanda lain yang perlu diwaspadai adalah puting yang tertarik ke dalam (retraksi atau inversi) secara tiba-tiba, serta keluarnya cairan bening berdarah atau cairan tidak wajar dari puting saat tidak sedang menyusui.',
          'Pada kulit payudara, perhatikan apakah muncul cekungan seperti lesung pipit, kerutan, atau permukaan kulit yang menebal dan berpori-pori besar menyerupai kulit jeruk (dikenal sebagai peau d\'orange).',
        ],
      ),
      ArticleSection(
        heading: 'Kemerahan dan Rasa Gatal yang Menetap',
        paragraphs: [
          'Kemerahan, ruam bersisik di sekitar puting yang menyerupai eksim namun tidak kunjung sembuh dengan salep biasa juga patut diperiksakan untuk menyingkirkan kemungkinan peradangan khusus.',
          'Ingat, menemukan salah satu tanda di atas bukan berarti kamu pasti terkena kanker. Segera buat janji temu dengan dokter untuk mendapatkan pemeriksaan yang tepat dan menenangkan pikiran.',
        ],
      ),
    ],
  ),

  // 3. Langkah Mudah SADARI (22 Agustus 2026)
  Article(
    id: 'art-003',
    title: 'Langkah Mudah SADARI: Periksa Payudara Sendiri di Rumah',
    category: 'SADARI',
    imageUrl: 'https://picsum.photos/seed/sadari_guide/800/450',
    publishedAt: DateTime(2026, 8, 22, 9, 15),
    readMinutes: 4,
    summary:
        'Panduan praktis langkah demi langkah melakukan Periksa Payudara Sendiri (SADARI) secara mandiri di rumah: waktu terbaik, posisi cermin, dan teknik perabaan.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Periksa Payudara Sendiri atau SADARI adalah metode skrining mandiri yang sangat sederhana, gratis, dan dapat dilakukan oleh setiap perempuan dalam kenyamanan rumah masing-masing. SADARI membantu kamu menjadi akrab dengan bentuk dan tekstur alami payudaramu.',
          'Dengan membiasakan diri melakukan SADARI secara teratur, kamu akan jauh lebih peka dan cepat menyadari apabila ada perubahan sekecil apa pun pada jaringan payudara.',
        ],
      ),
      ArticleSection(
        heading: 'Kapan Waktu Terbaik Melakukan SADARI?',
        paragraphs: [
          'Bagi wanita yang masih mengalami menstruasi, waktu paling ideal adalah sekitar 7 hingga 10 hari setelah hari pertama siklus haid. Pada periode ini, kadar hormon estrogen dan progesteron berada pada tingkat yang stabil, sehingga jaringan payudara terasa lebih lembut dan tidak membengkak.',
          'Bagi wanita yang sudah menopause atau sedang menggunakan kontrasepsi yang menghentikan haid, pilihlah satu tanggal tetap yang mudah diingat setiap bulannya, misalnya tanggal 1 atau tanggal lahirmu.',
        ],
      ),
      ArticleSection(
        heading: 'Langkah Melihat di Depan Cermin (Inspeksi Visual)',
        paragraphs: [
          'Berdirilah tanpa busana di depan cermin yang terang dengan posisi lengan lurus ke bawah di samping tubuh. Perhatikan bentuk, ukuran, warna kulit, dan posisi puting kedua payudara.',
          'Selanjutnya, angkat kedua lengan lurus ke atas dan perhatikan apakah ada lekukan kulit atau tarikan pada puting. Terakhir, letakkan kedua tangan di pinggang dan busungkan dada ke depan sambil berkaca untuk mengamati kontur permukaan payudara.',
        ],
      ),
      ArticleSection(
        heading: 'Langkah Meraba dengan Gerakan Melingkar (Palpasi)',
        paragraphs: [
          'Gunakan tiga bantalan jari tengah tangan kiri untuk memeriksa payudara kanan, dan sebaliknya. Gunakan tekanan bertahap: ringan (untuk lapisan permukaan kulit), sedang (lapisan tengah), dan kuat (jaringan mendekati tulang rusuk).',
          'Lakukan gerakan melingkar kecil searah jarum jam dari tepi luar payudara menuju puting. Periksa juga area lipatan ketiak untuk memastikan tidak ada pembesaran kelenjar getah bening, dan tekan puting dengan lembut untuk melihat apakah ada cairan tidak wajar.',
          'Ulangi teknik perabaan ini dalam posisi berbaring telentang dengan bantal kecil di bawah bahu sisi yang diperiksa. Bila menemukan kejanggalan, segera konsultasikan ke tenaga medis.',
        ],
      ),
    ],
  ),

  // 1. Artikel Lama 1 (14 Agustus 2026)
  Article(
    id: 'art-001',
    title: 'Benarkah Kanker Payudara di Usia Muda Lebih Ganas? Ini Faktanya',
    category: 'Ilmiah Populer',
    imageUrl: 'assets/images/artikel_usia_muda.png',
    publishedAt: DateTime(2026, 8, 14, 8, 2),
    readMinutes: 4,
    summary:
        'Mengulas fakta medis apakah kanker payudara yang terdiagnosis pada usia muda memiliki sifat yang lebih agresif, peran subtipe biologis, serta pilihan penanganannya.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Kasus kanker payudara pada wanita usia muda semakin menjadi perhatian. Kondisi ini menimbulkan anggapan bahwa kanker payudara yang menyerang wanita muda cenderung lebih ganas dibandingkan pasien yang berusia lebih tua.',
          'Namun, pakar onkologi menjelaskan bahwa usia biologis bukan satu-satunya faktor yang menentukan tingkat keganasan kanker payudara.',
        ],
      ),
      ArticleSection(
        heading: 'Apakah Usia Muda Berarti Kanker Lebih Ganas?',
        paragraphs: [
          'Pakar onkologi medis menjelaskan bahwa usia muda tidak secara otomatis membuat kanker payudara menjadi lebih agresif. Tingkat keganasan kanker lebih banyak ditentukan oleh subtipe biologis sel kanker dan stadium saat penyakit pertama kali ditemukan.',
          'Meski begitu, beberapa subtipe kanker yang memiliki laju pembelahan sel lebih aktif memang ditemukan dalam proporsi yang lebih tinggi pada wanita usia 30-an dan 40-an. Hal inilah yang kemudian membuat kanker payudara pada usia muda sering dipersepsikan lebih ganas.',
        ],
      ),
      ArticleSection(
        heading: 'Karakteristik Subtipe Kanker pada Pasien Muda',
        paragraphs: [
          'Salah satu subtipe yang lebih sering ditemukan pada pasien muda adalah triple-negative breast cancer dan HER2-positif. Kedua subtipe ini memiliki karakteristik pertumbuhan yang relatif lebih cepat dibandingkan subtipe reseptor hormon positif luminal.',
          'Selain itu, jaringan payudara wanita muda cenderung lebih padat, sehingga terkadang kelainan awal lebih sulit diraba jika tidak dibantu dengan pemeriksaan USG secara teratur.',
        ],
      ),
      ArticleSection(
        heading: 'Pengobatan yang Dipersonalisasi dan Harapan Kesembuhan',
        paragraphs: [
          'Penanganan kanker payudara modern saat ini dirancang secara spesifik sesuai kondisi dan profil sel setiap pasien. Bahkan pada stadium awal, dokter dapat menggunakan terapi target atau kemoterapi neoadjuvan sebelum operasi untuk mengecilkan ukuran tumor secara efektif.',
          'Pasien yang mendapatkan diagnosis pada usia muda tidak perlu langsung berkecil hati. Perkembangan terapi saat ini memberikan peluang remisi dan stabilitas penyakit yang sangat baik apabila penanganan dilakukan secara terencana oleh tim medis onkologi.',
        ],
      ),
    ],
  ),

  // 2. Artikel Lama 2 (07 Agustus 2026)
  Article(
    id: 'art-002',
    title: 'Tak Bergejala Bukan Berarti Aman, Kenali Risiko Kanker pada Payudara',
    category: 'Ilmiah Populer',
    imageUrl: 'assets/images/artikel_risiko_perempuan.png',
    publishedAt: DateTime(2026, 8, 7, 18, 12),
    readMinutes: 4,
    summary:
        'Merasa sehat bukan alasan menunda pemeriksaan. Pahami mengapa kanker payudara pada tahap awal sering kali berkembang dalam keheningan tanpa menimbulkan rasa nyeri.',
    sections: [
      ArticleSection(
        heading: null,
        paragraphs: [
          'Banyak wanita merasa dirinya berada dalam kondisi prima karena tidak mengalami keluhan fisik apa pun. Padahal, tidak adanya keluhan nyeri bukan berarti seseorang terbebas dari kemungkinan adanya perubahan sel abnormal di dalam tubuh.',
          'Kanker payudara pada stadium awal sering kali berkembang tanpa menimbulkan gejala yang kentara. Sebagian pasien baru menyadarinya ketika benjolan sudah membesar atau mulai tampak perubahan kontur kulit.',
        ],
      ),
      ArticleSection(
        heading: 'Kanker Bisa Berkembang Tanpa Gejala Awal',
        paragraphs: [
          'Kanker payudara masih menjadi salah satu ancaman kesehatan utama bagi wanita di Indonesia. Pada fase dini, pertumbuhan sel abnormal tidak memicu rasa sakit karena belum menekan serabut saraf di sekitarnya.',
          'Akibatnya, wanita yang hanya mengandalkan sensasi rasa sakit sering kali terlambat memeriksakan diri ke dokter, padahal deteksi pada tahap dini menawarkan peluang kesembuhan yang jauh lebih tinggi.',
        ],
      ),
      ArticleSection(
        heading: 'Pentingnya Deteksi Dini yang Terjadwal',
        paragraphs: [
          'Karena gejala fisik tidak selalu tampak di awal, skrining berkala menjadi kunci utama untuk menemukan kelainan sekecil mungkin. Deteksi dini memungkinkan penanganan medis diberikan sebelum sel menyebar ke kelenjar getah bening atau organ lain.',
          'Pemeriksaan mandiri (SADARI) setiap bulan dipadukan dengan pemeriksaan klinis oleh tenaga kesehatan (SADANIS), serta pemeriksaan USG atau mamografi sesuai kelompok usia adalah perlindungan terbaik.',
        ],
      ),
      ArticleSection(
        heading: 'Jangan Menunggu Gejala Baru Memeriksakan Diri',
        paragraphs: [
          'Merasa sehat adalah berkah yang patut disyukuri, tetapi menjaga kesehatan memerlukan tindakan preventif yang nyata. Mengenali faktor risiko pribadi dan disiplin melakukan pemeriksaan skrining adalah wujud cinta dan kepedulian terhadap diri sendiri dan keluarga.',
          'Semakin cepat kelainan ditemukan, semakin sederhana dan optimal proses penanganan yang dapat dilakukan oleh dokter.',
        ],
      ),
    ],
  ),
];

