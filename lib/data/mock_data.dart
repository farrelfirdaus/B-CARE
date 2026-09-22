import '../models/app_user.dart';
import '../models/comment.dart';
import '../models/post.dart';

/// Data Pengguna Tiruan (Mock Users)
final AppUser mockCurrentUser = AppUser(
  id: 'user_carmenita',
  name: 'Carmenita Lestari',
  avatarUrl: 'assets/images/profiles/download (6) 1.png',
);

final List<AppUser> mockUsers = [
  mockCurrentUser,
  AppUser(
    id: 'user_sarah',
    name: 'Sarah Gunawan',
    avatarUrl: 'assets/images/profiles/download (8) 1.png',
  ),
  AppUser(
    id: 'user_maya',
    name: 'Maya Kusuma',
    avatarUrl: 'assets/images/profiles/download (9) 1.png',
  ),
  AppUser(
    id: 'user_rina',
    name: 'Rina Handayani',
    avatarUrl: 'assets/images/profiles/download (10) 1.png',
  ),
  AppUser(
    id: 'user_anisa',
    name: 'Anisa Wijaya',
    avatarUrl: 'assets/images/profiles/nursing 1.png',
  ),
  AppUser(
    id: 'user_dewi',
    name: 'Dewi Rahmawati',
    avatarUrl: 'assets/images/profiles/Group 408.png',
  ),
];


/// Data Postingan Awal (Mock Posts) yang Suportif, Hangat & Positif
List<Post> getInitialMockPosts() {
  final now = DateTime.now();

  return [
    Post(
      id: 'post_1',
      author: mockUsers[1], // Sarah Gunawan
      text:
          'Hari ini genap 5 tahun sejak operasi pertamaku. Untuk teman-teman yang baru mulai proses atau sedang kemoterapi, ingat kalian tidak sendirian. Setiap tetes infus adalah langkah menuju kesembuhan. Peluk hangat untuk kalian semua! 🎗️❤️',
      likeCount: 42,
      isLiked: true,
      createdAt: now.subtract(const Duration(hours: 2)),
      comments: [
        Comment(
          id: 'comm_1_1',
          postId: 'post_1',
          author: mockUsers[2], // Maya Kusuma
          text:
              'Alhamdulillah Mbak Sarah, terima kasih sudah jadi lentera semangat buat kami yang baru mau mulai siklus kedua 🌸',
          likeCount: 12,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 1, minutes: 40)),
        ),
        Comment(
          id: 'comm_1_2',
          postId: 'post_1',
          author: mockUsers[1], // Sarah Gunawan (Reply ke Maya)
          text:
              'Semangat ya Mbak Maya! Jangan ragu istirahat kalau badan minta rehat. Kamu luar biasa tangguh! 💪',
          likeCount: 6,
          isLiked: true,
          parentCommentId: 'comm_1_1',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        ),
        Comment(
          id: 'comm_1_3',
          postId: 'post_1',
          author: mockUsers[3], // Rina Handayani (Reply ke Maya)
          text: 'Iya Mbak Maya, kita saling pegang tangan yaa, bismillah ❤️',
          likeCount: 4,
          isLiked: false,
          parentCommentId: 'comm_1_1',
          createdAt: now.subtract(const Duration(hours: 1, minutes: 5)),
        ),
        Comment(
          id: 'comm_1_4',
          postId: 'post_1',
          author: mockUsers[4], // Anisa Wijaya
          text: 'Terharu bacanya 🥹 Peluk erat sesama pejuang!',
          likeCount: 8,
          isLiked: false,
          createdAt: now.subtract(const Duration(minutes: 50)),
        ),
      ],
    ),
    Post(
      id: 'post_2',
      author: mockUsers[3], // Rina Handayani
      text:
          'Alhamdulillah selesai kemoterapi siklus ke-3 siang ini! Rasanya memang mual dan lemas, tapi dapet kiriman sup ayam hangat dari anak dan doa dari sahabat di sini bikin hati adem banget. Buat bunda-bunda yang lagi berjuang minggu ini, jangan lupa istirahat cukup ya. Kita pasti kuat! 💪✨',
      likeCount: 28,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 5)),
      comments: [
        Comment(
          id: 'comm_2_1',
          postId: 'post_2',
          author: mockCurrentUser, // Carmenita
          text:
              'Selamat Mbak Rina sudah menuntaskan siklus ke-3! Rehat yang nyaman ya, perbanyak minum air hangat 🍵❤️',
          likeCount: 5,
          isLiked: true,
          createdAt: now.subtract(const Duration(hours: 4)),
        ),
        Comment(
          id: 'comm_2_2',
          postId: 'post_2',
          author: mockUsers[3], // Rina (Reply ke Carmenita)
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
      author: mockUsers[2], // Maya Kusuma
      text:
          'Pagi pejuang hebat! 🌸 Mengingatkan kita semua: tidak apa-apa jika hari ini merasa lelah atau ingin menangis sejenak. Menjadi kuat bukan berarti tak boleh rapuh. Tarik napas perlahan, rawat diri dengan kasih sayang. Hari esok selalu membawa harapan baru 🌅',
      likeCount: 35,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 9)),
      comments: [
        Comment(
          id: 'comm_3_1',
          postId: 'post_3',
          author: mockUsers[5], // Dewi Rahmawati
          text:
              'Pesan ini datang tepat di saat aku lagi merasa cemas. Terima kasih banyak Mbak Maya 🕊️',
          likeCount: 7,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 7)),
        ),
      ],
    ),
    Post(
      id: 'post_4',
      author: mockUsers[4], // Anisa Wijaya
      text:
          'Baru selesai senam peregangan ringan khusus pemulihan pasca tindakan tadi pagi bersama teman-teman komunitas B-Care. Bahu terasa jauh lebih rileks dan energinya kembali segar. Ada yang mau ikutan sesi online minggu depan? Yuk saling menyemangati! 🧘‍♀️💖',
      likeCount: 19,
      isLiked: false,
      createdAt: now.subtract(const Duration(hours: 14)),
      comments: [
        Comment(
          id: 'comm_4_1',
          postId: 'post_4',
          author: mockUsers[1], // Sarah Gunawan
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
      author: mockCurrentUser, // Carmenita Lestari
      text:
          'Terima kasih untuk semua doa dan kata-kata penyemangat di komunitas ini. Setiap kali merasa cemas sebelum kontrol berkala, membaca cerita keberanian teman-teman di sini selalu memberi ketenangan luar biasa. Kita semua adalah pemenang dalam perjuangan ini! 🕊️💐',
      likeCount: 31,
      isLiked: true,
      createdAt: now.subtract(const Duration(days: 1)),
      comments: [
        Comment(
          id: 'comm_5_1',
          postId: 'post_5',
          author: mockUsers[3], // Rina Handayani
          text:
              'Sama-sama Mbak Carmen! Komunitas ini rumah kedua bagi kita semua untuk saling menguatkan 💕',
          likeCount: 9,
          isLiked: false,
          createdAt: now.subtract(const Duration(hours: 20)),
        ),
      ],
    ),
  ];
}
