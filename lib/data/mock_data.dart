import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/post.dart';

/// Data Pengguna Tiruan (Mock Users)
final AppUser mockCurrentUser = AppUser(
  id: '5yFEr30QhLhmhYiAYg3ecJ5636J2',
  name: 'Carmenita Lestari',
  avatarUrl: 'assets/images/profiles/carmenita_lestari.png',
);

final List<AppUser> mockUsers = [
  mockCurrentUser,
  AppUser(
    id: 'user_sarah',
    name: 'Sarah Gunawan',
    avatarUrl: 'assets/images/profiles/sarah_gunawan.png',
  ),
  AppUser(
    id: 'user_laura',
    name: 'Laura Ayu ST',
    avatarUrl: 'assets/images/profiles/laura_ayu_st.png',
  ),
  AppUser(
    id: 'user_cleoparaya',
    name: 'Cleoparaya Tyas',
    avatarUrl: 'assets/images/profiles/cleoparaya_tyas.png',
  ),
  AppUser(
    id: 'user_suster_permata',
    name: 'Suster Permata',
    avatarUrl: 'assets/images/profiles/suster_permata.png',
  ),
  AppUser(
    id: 'user_viola',
    name: 'Viola Nadya Ananta',
    avatarUrl: 'assets/images/profiles/viola_nadya_ananta.png',
  ),
];


/// Data Postingan Awal (Mock Posts) yang Suportif, Hangat & Positif
List<Post> getInitialMockPosts() {
  final now = DateTime.now();

  const carmenitaStory =
      'Awalnya aku takut banget buat SADARI sendiri, apalagi periksa ke dokter. Tapi makin ditunda, makin cemas. Akhirnya aku beranikan diri, dan berhasil melakukan SADARI dengan tenang. Ternyata tidak semenakutkan yang dibayangkan.';

  final userCarmenita = AppUser(
    id: 'user_carmenitalestari',
    name: 'carmenitalestari',
    avatarUrl: 'assets/images/profiles/carmenita_lestari.png',
  );

  return [
    Post(
      id: 'post_1',
      author: mockUsers[1], // Sarah Gunawan
      text:
          'Hari ini genap 5 tahun sejak operasi pertamaku. Untuk teman-teman yang baru mulai proses atau sedang kemoterapi, ingat kalian tidak sendirian. Setiap tetes infus adalah langkah menuju kesembuhan. Peluk hangat untuk kalian semua! 🎗️❤️',
      likeCount: 42,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 2)),
      comments: [
        Comment(
          id: 'comm_1_1',
          postId: 'post_1',
          author: mockUsers[2],
          text:
              'Alhamdulillah Mbak Sarah, terima kasih sudah jadi lentera semangat buat kami yang baru mau mulai siklus kedua 🌸',
          likeCount: 12,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 1, minutes: 40)),
        ),
        Comment(
          id: 'comm_1_2',
          postId: 'post_1',
          author: mockUsers[1],
          text:
              'Semangat ya Mbak Laura! Jangan ragu istirahat kalau badan minta rehat. Kamu luar biasa tangguh! 💪',
          likeCount: 6,
          isLiked: false,
          parentCommentId: 'comm_1_1',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        ),
        Comment(
          id: 'comm_1_3',
          postId: 'post_1',
          author: mockUsers[3],
          text: 'Iya Mbak Laura, kita saling pegang tangan yaa, bismillah ❤️',
          likeCount: 4,
          isLiked: false,
          parentCommentId: 'comm_1_1',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 5)),
        ),
        Comment(
          id: 'comm_1_4',
          postId: 'post_1',
          author: mockUsers[4],
          text: 'Terharu bacanya 🥹 Peluk erat sesama pejuang!',
          likeCount: 8,
          isLiked: false,
          createdAt: now.subtract(const Duration(minutes: 50)),
        ),
      ],
    ),
    Post(
      id: 'post_carmenita_1',
      author: userCarmenita,
      text: carmenitaStory,
      likeCount: 15,
      createdAt: now.subtract(const Duration(minutes: 30)),
      alasanLaporan: [
        'Berpotensi menyesatkan terkait saran medis',
        'Berpotensi menyesatkan terkait saran medis',
      ],
    ),
    Post(
      id: 'post_carmenita_2',
      author: userCarmenita,
      text: carmenitaStory,
      likeCount: 8,
      createdAt: now.subtract(const Duration(hours: 1)),
      alasanLaporan: [
        'Berpotensi menyesatkan terkait saran medis',
        'Berpotensi menyesatkan terkait saran medis',
      ],
    ),
    Post(
      id: 'post_carmenita_3',
      author: userCarmenita,
      text: carmenitaStory,
      likeCount: 24,
      createdAt: now.subtract(const Duration(hours: 3)),
      alasanLaporan: [],
    ),
    Post(
      id: 'post_carmenita_4',
      author: userCarmenita,
      text: carmenitaStory,
      likeCount: 5,
      createdAt: now.subtract(const Duration(hours: 5)),
      alasanLaporan: [],
    ),
    Post(
      id: 'post_2',
      author: mockUsers[3],
      text:
          'Alhamdulillah selesai kemoterapi siklus ke-3 siang ini! Rasanya memang mual dan lemas, tapi dapet kiriman sup ayam hangat dari anak dan doa dari sahabat di sini bikin hati adem banget. Buat bunda-bunda yang lagi berjuang minggu ini, jangan lupa istirahat cukup ya. Kita pasti kuat! 💪✨',
      likeCount: 28,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 5)),
      comments: [
        Comment(
          id: 'comm_2_1',
          postId: 'post_2',
          author: mockCurrentUser,
          text:
              'Selamat Mbak Cleo sudah menuntaskan siklus ke-3! Rehat yang nyaman ya, perbanyak minum air hangat 🍵❤️',
          likeCount: 5,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 4)),
        ),
        Comment(
          id: 'comm_2_2',
          postId: 'post_2',
          author: mockUsers[3],
          text: 'Makasih banyak Mbak Carmenita sayang 🥰 sehat selalu ya!',
          likeCount: 2,
          isLiked: false,
          parentCommentId: 'comm_2_1',
          createdAt: now.subtract(const Duration(hours: 3, minutes: 30)),
        ),
      ],
    ),
    Post(
      id: 'post_3',
      author: mockUsers[2],
      text:
          'Pagi pejuang hebat! 🌸 Mengingatkan kita semua: tidak apa-apa jika hari ini merasa lelah atau ingin menangis sejenak. Menjadi kuat bukan berarti tak boleh rapuh. Tarik napas perlahan, rawat diri dengan kasih sayang. Hari esok selalu membawa harapan baru 🌅',
      likeCount: 35,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 9)),
      comments: [
        Comment(
          id: 'comm_3_1',
          postId: 'post_3',
          author: mockUsers[5],
          text:
              'Pesan ini datang tepat di saat aku lagi merasa cemas. Terima kasih banyak Mbak Laura 🕊️',
          likeCount: 7,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 7)),
        ),
      ],
    ),
    Post(
      id: 'post_4',
      author: mockUsers[4],
      text:
          'Baru selesai senam peregangan ringan khusus pemulihan pasca tindakan tadi pagi bersama teman-teman komunitas B-Care. Bahu terasa jauh lebih rileks dan energinya kembali segar. Ada yang mau ikutan sesi online minggu depan? Yuk saling menyemangati! 🧘‍♀️💖',
      likeCount: 19,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 14)),
      comments: [
        Comment(
          id: 'comm_4_1',
          postId: 'post_4',
          author: mockUsers[1],
          text:
              'Mau ikut dong sesi minggu depan! Kangen kumpul virtual bareng bunda-bunda 🙋‍♀️',
          likeCount: 3,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 12)),
        ),
      ],
    ),
    Post(
      id: 'post_5',
      author: mockUsers[5],
      text:
          'Terima kasih untuk semua doa dan kata-kata penyemangat di komunitas ini. Setiap kali merasa cemas sebelum kontrol berkala, membaca cerita keberanian teman-teman di sini selalu memberi ketenangan luar biasa. Kita semua adalah pemenang dalam perjuangan ini! 🕊️💐',
      likeCount: 31,
      isLiked: false,
      createdAt: now.subtract(const Duration(days: 1)),
      comments: [
        Comment(
          id: 'comm_5_1',
          postId: 'post_5',
          author: mockUsers[3],
          text:
              'Sama-sama Mbak Viola! Komunitas ini rumah kedua bagi kita semua untuk saling menguatkan 💕',
          likeCount: 9,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 20)),
        ),
      ],
    ),
  ];
}

/// Mengonversi mock posts + komentar ke format Firestore Map untuk di-seed
Future<void> seedMockPostsToFirestore() async {
  final db = FirebaseFirestore.instance;

  // Cek apakah sudah ada data
  final existing = await db.collection('community_posts').limit(1).get();
  if (existing.docs.isNotEmpty) return; // Sudah ada, skip seeding

  final posts = getInitialMockPosts();
  final batch = db.batch();

  for (final post in posts) {
    final postRef = db.collection('community_posts').doc(post.id);
    batch.set(postRef, {
      'authorId': post.author.id,
      'authorName': post.author.name,
      'authorAvatarUrl': post.author.avatarUrl,
      'text': post.text,
      'likeCount': post.likeCount,
      'commentCount': post.comments.length,
      'createdAt': Timestamp.fromDate(post.createdAt),
      'deletedAt': null,
      'reports': post.reports.map((r) => r.toMap()).toList(),
    });

    for (final comment in post.comments) {
      final commentRef =
          db.collection('community_comments').doc(comment.id);
      batch.set(commentRef, {
        'postId': post.id,
        'authorId': comment.author.id,
        'authorName': comment.author.name,
        'authorAvatarUrl': comment.author.avatarUrl,
        'text': comment.text,
        'likeCount': comment.likeCount,
        'parentCommentId': comment.parentCommentId,
        'createdAt': Timestamp.fromDate(comment.createdAt),
        'deletedAt': null,
      });
    }
  }

  await batch.commit();
}
