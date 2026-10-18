import '../models/artikel_model.dart';

/// Daftar data 6 artikel edukasi kesehatan B-Care
const List<ArtikelModel> artikelList = [
  // ARTIKEL 1: Ditolak
  ArtikelModel(
    id: 'ART-001',
    gambar: 'assets/images/artikel_stadium_kanker.png',
    kategori: 'Artikel Ilmiah Populer',
    judul: '5 Tahap Stadium Kanker Payudara dan Pengobatannya',
    tanggal: '02 Agustus 2025',
    waktuBaca: '18.24 WIB',
    isiKonten:
        'Setiap pasien kanker payudara mendapatkan pengobatan sesuai dengan stadium penyakitnya. Stadium kanker menunjukkan sejauh mana sel kanker berkembang dan menyebar ke bagian tubuh lainnya.\n\nPembagian Stadium Kanker Payudara\nStadium kanker payudara ditentukan berdasarkan metode TNM, yaitu ukuran tumor, penyebaran ke kelenjar getah bening, dan penyebaran ke organ tubuh lainnya.\n\nStadium 0\nSel abnormal masih berada di saluran jaringan payudara dan belum menyebar ke jaringan sehat di sekitarnya. Stadium ini dikenal sebagai kanker non-invasif.\n\nStadium I\nKanker masih berada pada tahap awal. Tumor umumnya berukuran kurang dari 2 cm dan belum menyebar luas ke kelenjar getah bening. Deteksi dini melalui SADARI dan skrining rutin dapat membantu menemukan kanker lebih cepat.\n\nStadium II\nTumor biasanya berukuran sekitar 2-5 cm dan dapat mulai menyebar ke beberapa kelenjar getah bening, tetapi belum menyebar ke organ tubuh yang jauh.\n\nStadium III\nKanker sudah lebih lanjut secara lokal. Tumor dapat berukuran lebih dari 5 cm dan telah menyebar ke kelenjar getah bening, tetapi belum mencapai organ tubuh lainnya.\n\nStadium IV\nPada tahap ini, kanker telah menyebar atau bermetastasis ke organ lain, seperti paru-paru, hati, atau otak. Pengobatan bertujuan mengurangi gejala, meningkatkan kualitas hidup, dan memperpanjang harapan hidup.\n\nPentingnya Deteksi Dini\nSemakin cepat kanker payudara ditemukan, semakin besar peluang untuk mendapatkan penanganan yang tepat. Oleh karena itu, lakukan SADARI secara rutin dan segera periksa ke tenaga kesehatan jika menemukan perubahan pada payudara.',
    penulis: 'Ihda Fadila',
    ditinjauOleh: 'dr. Bob Andinata Sp.B (K) Onk',
    status: 'Ditolak',
    gambarDariFile: false,
  ),

  // ARTIKEL 2: Draft
  ArtikelModel(
    id: 'ART-002',
    gambar: 'assets/images/artikel_duduk_lama.png',
    kategori: 'Artikel Ilmiah Populer',
    judul: 'Terlalu Lama Duduk Bisa Picu Kanker? Kok Bisa',
    tanggal: '02 September 2026',
    waktuBaca: '07.30 WIB',
    isiKonten:
        'Kebiasaan terlalu lama duduk atau sedentary lifestyle sering dianggap sepele. Padahal, kurangnya aktivitas fisik dapat berkaitan dengan peningkatan risiko berbagai penyakit, termasuk kanker. Namun, kanker tidak disebabkan oleh satu faktor saja.\n\nApa Hubungannya dengan Kanker?\nGaya hidup yang minim aktivitas fisik dapat berkontribusi terhadap peningkatan BMI (indeks massa tubuh) dan berkurangnya massa otot. Kondisi tersebut berkaitan dengan obesitas yang diketahui sebagai salah satu faktor risiko kanker.\n\nKanker yang Berhubungan dengan Gaya Hidup Sedentari\nPenelitian yang dipublikasikan pada 2026 menunjukkan bahwa perilaku sedentari dalam jangka panjang kemungkinan berkaitan dengan peningkatan risiko kanker payudara dan kanker usus besar. Bukti terbatas juga ditemukan pada kanker paru-paru dan ovarium.\n\nJangan Terlalu Lama Duduk\nTerlalu banyak duduk dan minim aktivitas fisik perlu menjadi perhatian. Meskipun bukan satu-satunya penyebab kanker, gaya hidup aktif dapat membantu menjaga kesehatan dan mengurangi berbagai faktor risiko.',
    penulis: 'Devandra Abi Prasetyo',
    ditinjauOleh: null,
    status: 'Draft',
    gambarDariFile: false,
  ),

  // ARTIKEL 3: Draft
  ArtikelModel(
    id: 'ART-003',
    gambar: 'assets/images/artikel_stress_tinggi.png',
    kategori: 'Artikel Ilmiah Populer',
    judul: 'Terkena Kanker Payudara, Tingkat Stress Tinggi Bisa Jadi Pemicu',
    tanggal: '30 Agustus 2026',
    waktuBaca: '14.01 WIB',
    isiKonten:
        'Kasus kanker payudara kini semakin banyak ditemukan pada wanita usia muda. Jika sebelumnya lebih sering ditemukan pada wanita berusia di atas 50 tahun, saat ini kanker payudara juga banyak ditemukan pada wanita usia 30-an, bahkan di bawah 40 tahun.\n\nStres dan Kanker Payudara\nTingkat stres yang tinggi disebut dapat menjadi salah satu faktor yang berperan. Stres berkepanjangan dapat memicu peradangan di dalam tubuh. Kondisi ini terjadi karena tubuh terus melepaskan hormon stres, seperti kortisol dan norepinefrin.\nPelepasan hormon tersebut secara terus-menerus dapat merangsang peradangan kronis. Dalam jangka panjang, peradangan dapat memengaruhi DNA sel dan menurunkan kemampuan sistem kekebalan tubuh dalam mengawasi sel yang mengalami perubahan.\n\nTidak Semua Benjolan adalah Kanker\nMunculnya benjolan pada payudara memang dapat menimbulkan kekhawatiran, tetapi tidak semua benjolan berarti kanker. Beberapa benjolan dapat bersifat jinak, seperti kista, fibroadenoma, atau perubahan fibrokistik.\nUntuk mengetahui apakah benjolan berbahaya atau tidak, pemeriksaan dengan meraba saja belum cukup. Pemeriksaan dapat dilanjutkan dengan USG atau mamografi. Jika hasil pemeriksaan menunjukkan adanya sesuatu yang mencurigakan, dokter dapat menyarankan biopsi untuk memastikan diagnosis melalui pemeriksaan jaringan.\n\nPentingnya Deteksi Dini\nPerubahan atau benjolan pada payudara sebaiknya tidak diabaikan, terutama jika menetap atau menimbulkan perubahan lain. Deteksi dini dapat membantu mengetahui kondisi payudara lebih cepat sehingga penanganan dapat diberikan sesuai kebutuhan.\nKarena itu, penting bagi wanita untuk lebih mengenali kondisi payudaranya sendiri dan segera berkonsultasi dengan tenaga kesehatan apabila menemukan perubahan yang tidak biasa.',
    penulis: 'Khadijah Nur Azizah',
    ditinjauOleh: null,
    status: 'Draft',
    gambarDariFile: false,
  ),

  // ARTIKEL 4: Dipublikasikan
  ArtikelModel(
    id: 'ART-004',
    gambar: 'assets/images/artikel_usia_muda.png',
    kategori: 'Artikel Ilmiah Populer',
    judul: 'Benarkah Kanker Payudara di Usia Muda Lebih Ganas? Ini Faktanya',
    tanggal: '14 Agustus 2026',
    waktuBaca: '08.02 WIB',
    isiKonten:
        'Kasus kanker payudara pada wanita usia muda semakin menjadi perhatian. Kondisi ini menimbulkan anggapan bahwa kanker payudara yang menyerang wanita muda cenderung lebih ganas dibandingkan pasien yang berusia lebih tua. Namun, pakar menjelaskan bahwa usia bukan satu-satunya faktor yang menentukan tingkat keganasan kanker.\n\nApakah Usia Muda Berarti Kanker Lebih Ganas?\nMenurut Prof. Lee Ji-eun, pakar onkologi medis dari Seoul St Mary\'s Hospital, usia muda tidak secara otomatis membuat kanker payudara menjadi lebih agresif. Tingkat keganasan kanker lebih banyak ditentukan oleh subtipe kanker dan stadium saat penyakit ditemukan.\n\nMeski begitu, beberapa subtipe kanker yang lebih agresif memang ditemukan dalam proporsi lebih tinggi pada wanita usia 30-an dan 40-an. Hal inilah yang kemudian membuat kanker payudara pada usia muda sering dianggap lebih ganas.\n\nSubtipe Kanker yang Lebih Agresif\nSalah satu jenis yang lebih sering ditemukan pada pasien muda adalah triple-negative breast cancer. Data dalam artikel menunjukkan subtipe ini mencakup sekitar 22,8% kasus pada pasien usia 15-39 tahun, dibandingkan 11,7% pada kelompok usia 50 tahun ke atas.\n\nSelain itu, kanker payudara HER2-positif juga ditemukan lebih banyak pada pasien muda, yaitu sekitar 28,2%, dibandingkan 16,6% pada kelompok usia yang lebih tua. Kedua subtipe tersebut cenderung memiliki karakteristik yang lebih agresif.\n\nPengobatan Tidak Selalu Sama\nPenanganan kanker payudara disesuaikan dengan kondisi dan subtipe kanker setiap pasien. Bahkan pada stadium awal, ada pasien yang mungkin tidak membutuhkan kemoterapi, sementara pasien lainnya justru memerlukannya.\n\nPada kanker dengan karakteristik agresif, dokter dapat menggunakan kemoterapi neoadjuvan, yaitu kemoterapi yang diberikan sebelum operasi dengan tujuan membantu mengecilkan tumor. Perkembangan terapi saat ini juga memberikan lebih banyak pilihan bagi pasien dengan kanker payudara agresif.\n\nJangan Langsung Panik\nPasien yang mendapatkan diagnosis kanker payudara, termasuk pada usia muda, tidak perlu langsung beranggapan bahwa penyakitnya pasti lebih ganas. Respons terhadap pengobatan dapat berbeda pada setiap pasien. Bahkan pasien dengan subtipe agresif tetap memiliki peluang untuk mendapatkan kondisi yang stabil melalui terapi yang sesuai.\n\nHal terpenting adalah mengetahui subtipe dan stadium kanker, kemudian mendiskusikan pilihan pengobatan dengan tim medis. Informasi dari internet sebaiknya tidak dijadikan dasar untuk menentukan pengobatan sendiri.',
    penulis: 'Sarah Oktaviani Alam',
    ditinjauOleh: null,
    status: 'Dipublikasikan',
    gambarDariFile: false,
  ),

  // ARTIKEL 5: Dipublikasikan
  ArtikelModel(
    id: 'ART-005',
    gambar: 'assets/images/artikel_risiko_perempuan.png',
    kategori: 'Artikel Ilmiah Populer',
    judul:
        'Tak Bergejala Bukan Berarti Aman, Kenali Risiko Kanker pada Perempuan',
    tanggal: '07 Agustus 2026',
    waktuBaca: '18.12 WIB',
    isiKonten:
        'Banyak perempuan merasa dirinya sehat karena tidak mengalami keluhan apa pun. Padahal, tidak adanya gejala bukan berarti seseorang terbebas dari risiko penyakit serius. Kanker payudara dan kanker serviks dapat berkembang tanpa gejala yang jelas, terutama pada tahap awal.\n\nKanker Bisa Berkembang Tanpa Gejala\nKanker payudara masih menjadi salah satu ancaman kesehatan bagi perempuan di Indonesia. Pada stadium awal, kanker payudara sering kali belum menimbulkan keluhan yang jelas. Sebagian pasien baru memeriksakan diri setelah menemukan benjolan, nyeri, atau perubahan pada payudara.\n\nKondisi serupa juga dapat terjadi pada kanker serviks. Penyakit ini umumnya tidak menunjukkan keluhan khas pada tahap awal sehingga seseorang bisa merasa sehat meskipun sudah mengalami perubahan sel yang berisiko berkembang menjadi kanker.\n\nPentingnya Deteksi Dini\nKarena gejala tidak selalu muncul sejak awal, skrining dan pemeriksaan rutin menjadi langkah penting untuk menemukan kelainan sedini mungkin. Deteksi lebih awal memungkinkan penanganan diberikan sebelum penyakit berkembang ke tahap yang lebih lanjut.\n\nUntuk kanker payudara, pemeriksaan dapat dilakukan sesuai usia dan faktor risiko, termasuk USG payudara dan mammografi. Sementara itu, skrining kanker serviks dapat dilakukan melalui Pap Smear atau pemeriksaan HPV DNA.\n\nJangan Menunggu Gejala\nMerasa sehat bukan alasan untuk mengabaikan pemeriksaan kesehatan. Mengenali faktor risiko, melakukan skrining secara berkala, dan segera berkonsultasi apabila menemukan perubahan yang tidak biasa dapat membantu mendeteksi kanker lebih awal.\n\nSemakin cepat kelainan ditemukan, semakin cepat pula penanganan dapat dilakukan. Deteksi dini menjadi salah satu langkah penting untuk meningkatkan peluang keberhasilan pengobatan dan menjaga kualitas hidup.',
    penulis: 'Hana Nushratu',
    ditinjauOleh: null,
    status: 'Dipublikasikan',
    gambarDariFile: false,
  ),

  // ARTIKEL 6: Draft
  ArtikelModel(
    id: 'ART-006',
    gambar: 'assets/images/artikel_jenis_kanker.png',
    kategori: 'Artikel Ilmiah Populer',
    judul:
        'Perempuan Harus Tahu, ini Jenis Kanker yang Beresiko dan Diwaspadai',
    tanggal: '21 Maret 2026',
    waktuBaca: '05.30 WIB',
    isiKonten:
        'Kanker pada perempuan masih menjadi perhatian penting karena dapat menyerang berbagai organ tubuh dan sering kali tidak menunjukkan gejala yang jelas pada tahap awal. Akibatnya, banyak kasus baru diketahui ketika penyakit sudah berkembang lebih jauh. Dengan mengenali gejala dan melakukan pemeriksaan kesehatan secara rutin, peluang penanganan sejak dini dapat menjadi lebih besar.\n\n1. Kanker Serviks\nKanker serviks merupakan salah satu jenis kanker yang sering terjadi pada perempuan. Penyakit ini menyerang leher rahim dan umumnya berkaitan dengan infeksi virus tertentu. Pada tahap awal, kanker serviks sering tidak menunjukkan gejala yang nyata sehingga seseorang dapat merasa sehat tanpa menyadari adanya perubahan pada tubuh.\n\nKarena gejalanya dapat sulit dikenali sejak awal, pemeriksaan kesehatan secara rutin menjadi penting. Deteksi dini dapat membantu menemukan adanya kondisi berkembang menjadi lebih serius.\n\n2. Kanker Ovarium\nKanker ovarium merupakan kanker yang menyerang indung telur, yaitu organ yang memiliki peran penting dalam sistem reproduksi perempuan. Salah satu tantangan dari penyakit ini adalah gejalanya sering tidak terasa jelas pada tahap awal.\n\nBeberapa keluhan yang dapat muncul antara lain perut terasa kembung, nyeri, atau lebih cepat merasa kenyang saat makan. Gejala tersebut terkadang dianggap sebagai masalah kesehatan biasa sehingga tidak segera diperiksakan.\n\n3. Kanker Rahim\nKanker rahim atau kanker endometrium merupakan kanker yang menyerang lapisan dalam rahim. Penyakit ini lebih banyak ditemukan pada perempuan dewasa, terutama setelah memasuki masa menopause.\n\nSalah satu tanda yang perlu diperhatikan adalah perdarahan yang tidak normal, khususnya perdarahan yang terjadi di luar siklus menstruasi. Kondisi seperti ini sebaiknya tidak diabaikan dan perlu mendapatkan pemeriksaan lebih lanjut.\n\n4. Kanker Payudara\nKanker payudara merupakan salah satu jenis kanker yang paling sering terjadi pada perempuan. Penyakit ini terjadi ketika sel-sel pada jaringan payudara tumbuh secara tidak normal dan dapat membentuk tumor.\n\nBeberapa perubahan yang perlu diperhatikan antara lain munculnya benjolan pada payudara, perubahan bentuk payudara, atau perubahan pada kulit di sekitar payudara. Meski demikian, tidak semua benjolan merupakan kanker sehingga pemeriksaan lebih lanjut tetap diperlukan untuk mengetahui penyebabnya.\n\nPentingnya Mengenali Kondisi Tubuh\nTidak semua kanker langsung menunjukkan gejala ketika masih berada pada tahap awal. Oleh karena itu, perempuan perlu lebih memperhatikan perubahan yang terjadi pada tubuh dan tidak menganggap remeh keluhan yang muncul secara terus-menerus.\nSelain melakukan pemeriksaan kesehatan secara teratur, menjaga pola hidup sehat juga dapat membantu mengurangi risiko berbagai penyakit. Informasi yang tepat dan kesadaran terhadap kondisi tubuh dapat membantu perempuan mengambil langkah yang lebih cepat ketika menemukan sesuatu yang tidak biasa.\n\nJangan Tunggu Sampai Gejala Berat\nMendeteksi kanker lebih awal dapat membantu proses penanganan dilakukan dengan lebih cepat. Jika terdapat perubahan tubuh yang tidak biasa atau keluhan yang menetap, sebaiknya segera berkonsultasi dengan tenaga kesehatan.\nKenali tubuh, lakukan pemeriksaan secara rutin, dan jangan abaikan perubahan yang terjadi.',
    penulis: 'Trimina Klara',
    ditinjauOleh: null,
    status: 'Draft',
    gambarDariFile: false,
  ),
];
