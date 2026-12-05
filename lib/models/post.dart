import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_user.dart';
import 'comment.dart';

/// Data Model untuk entitas Laporan pada Postingan
class PostReport {
  final String reason;
  final DateTime createdAt;
  bool isDismissed;

  PostReport({
    required this.reason,
    DateTime? createdAt,
    this.isDismissed = false,
  }) : createdAt = createdAt ?? DateTime.now();

  PostReport copyWith({
    String? reason,
    DateTime? createdAt,
    bool? isDismissed,
  }) {
    return PostReport(
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
      isDismissed: isDismissed ?? this.isDismissed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reason': reason,
      'createdAt': Timestamp.fromDate(createdAt),
      'isDismissed': isDismissed,
    };
  }

  factory PostReport.fromMap(Map<String, dynamic> map) {
    return PostReport(
      reason: (map['reason'] as String?) ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isDismissed: (map['isDismissed'] as bool?) ?? false,
    );
  }
}

/// Data Model untuk Postingan Cerita & Dukungan di B-Care Community
class Post {
  final String id;
  final AppUser author;
  final String text;
  final String? imageUrl;
  int likeCount;
  bool isLiked;
  final List<Comment> comments;
  final DateTime createdAt;
  final List<PostReport> reports;
  final DateTime? deletedAt; // null = aktif; non-null = soft-deleted
  final String moderationStatus; // 'visible' atau 'held' (default 'visible')
  final int _storedCommentCount;

  Post({
    required this.id,
    AppUser? author,
    String? namaPengguna,
    String? text,
    String? isiCerita,
    this.imageUrl,
    this.likeCount = 0,
    this.isLiked = false,
    List<Comment>? comments,
    DateTime? createdAt,
    List<String>? alasanLaporan,
    List<PostReport>? reports,
    this.deletedAt,
    this.moderationStatus = 'visible',
    int? commentCount,
  })  : author = author ??
            AppUser(
              id: 'user_$id',
              name: namaPengguna ?? 'Pengguna',
              avatarUrl: '',
            ),
        text = text ?? isiCerita ?? '',
        createdAt = createdAt ?? DateTime.now(),
        comments = comments ?? [],
        reports = reports ??
            (alasanLaporan != null
                ? alasanLaporan.map((r) => PostReport(reason: r)).toList()
                : []),
        _storedCommentCount = commentCount ?? 0;

  /// Getter daftar alasan laporan aktif (yang belum diabaikan/dismissed)
  List<String> get alasanLaporan =>
      reports.where((r) => !r.isDismissed).map((r) => r.reason).toList();

  /// Setter alasan laporan (kompatibel dengan inisialisasi / mutasi langsung)
  set alasanLaporan(List<String> reasons) {
    reports.clear();
    reports.addAll(reasons.map((r) => PostReport(reason: r)));
  }

  /// Menandai semua laporan aktif sebagai diabaikan (dismissed)
  void dismissAllReports() {
    for (final report in reports) {
      report.isDismissed = true;
    }
  }

  /// Menambahkan laporan baru
  void addReport(String reason) {
    reports.add(PostReport(reason: reason));
  }

  /// Alias getter sesuai nama bahasa Indonesia untuk admin
  String get namaPengguna => author.name;
  String get isiCerita => text;

  /// Jumlah seluruh komentar (termasuk reply) — fallback ke _storedCommentCount dari Firestore jika comments kosong
  int get commentCount =>
      comments.isNotEmpty ? comments.where((c) => !c.isDeleted).length : _storedCommentCount;

  /// Getter apakah postingan dilaporkan aktif
  bool get dilaporkan => alasanLaporan.isNotEmpty;

  /// Jumlah laporan aktif
  int get jumlahLaporan => alasanLaporan.length;

  /// Apakah postingan sudah dihapus (soft delete)
  bool get isDeleted => deletedAt != null;

  /// Apakah postingan ditahan oleh sistem moderasi ("held")
  bool get isHeld => moderationStatus == 'held';

  /// Apakah postingan dapat tampil di publik ("visible" atau dokumen lama tanpa field ini)
  bool get isVisible => moderationStatus != 'held';

  /// Membuat Post dari dokumen Firestore
  factory Post.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawImageUrl = (data['imageUrl'] as String?)?.trim();
    return Post(
      id: doc.id,
      author: AppUser(
        id: (data['authorId'] as String?) ?? doc.id,
        name: (data['authorName'] as String?) ?? 'Pengguna',
        avatarUrl: (data['authorAvatarUrl'] as String?) ?? '',
      ),
      text: (data['text'] as String?) ?? '',
      imageUrl: (rawImageUrl != null && rawImageUrl.isNotEmpty)
          ? rawImageUrl
          : null,
      likeCount: (data['likeCount'] as num?)?.toInt() ?? 0,
      commentCount: (data['commentCount'] as num?)?.toInt() ?? 0,
      isLiked: false, // ditentukan setelah query post_likes
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      deletedAt: data['deletedAt'] is Timestamp
          ? (data['deletedAt'] as Timestamp).toDate()
          : null,
      moderationStatus: (data['moderationStatus'] as String?) ?? 'visible',
      reports: (data['reports'] as List<dynamic>?)
              ?.map((r) => PostReport.fromMap(r as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  /// Mengonversi Post ke Map untuk disimpan ke Cloud Firestore
  Map<String, dynamic> toMap() {
    return {
      'authorId': author.id,
      'authorName': author.name,
      'authorAvatarUrl': author.avatarUrl,
      'text': text,
      'imageUrl': imageUrl,
      'likeCount': likeCount,
      'commentCount': commentCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'deletedAt': deletedAt != null ? Timestamp.fromDate(deletedAt!) : null,
      'moderationStatus': moderationStatus,
      'reports': reports.map((r) => r.toMap()).toList(),
    };
  }

  Post copyWith({
    String? id,
    AppUser? author,
    String? text,
    String? imageUrl,
    bool clearImageUrl = false,
    int? likeCount,
    bool? isLiked,
    List<Comment>? comments,
    DateTime? createdAt,
    List<String>? alasanLaporan,
    List<PostReport>? reports,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    String? moderationStatus,
    int? commentCount,
  }) {
    return Post(
      id: id ?? this.id,
      author: author ?? this.author,
      text: text ?? this.text,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? List.from(this.comments),
      createdAt: createdAt ?? this.createdAt,
      reports: reports ??
          (alasanLaporan != null
              ? alasanLaporan.map((r) => PostReport(reason: r)).toList()
              : this.reports.map((r) => r.copyWith()).toList()),
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      moderationStatus: moderationStatus ?? this.moderationStatus,
      commentCount: commentCount ?? _storedCommentCount,
    );
  }
}
