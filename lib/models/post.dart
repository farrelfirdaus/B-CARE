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
}

/// Data Model untuk Postingan Cerita & Dukungan di B-Care Community
class Post {
  final String id;
  final AppUser author;
  final String text;
  int likeCount;
  bool isLiked;
  final List<Comment> comments;
  final DateTime createdAt;
  final List<PostReport> reports;

  Post({
    required this.id,
    AppUser? author,
    String? namaPengguna,
    String? text,
    String? isiCerita,
    this.likeCount = 0,
    this.isLiked = false,
    List<Comment>? comments,
    DateTime? createdAt,
    List<String>? alasanLaporan,
    List<PostReport>? reports,
  })  : author = author ??
            AppUser(
              id: 'user_$id',
              name: namaPengguna ?? 'Pengguna',
              avatarUrl: 'assets/images/profiles/carmenita_lestari.png',
            ),
        text = text ?? isiCerita ?? '',
        createdAt = createdAt ?? DateTime.now(),
        comments = comments ?? [],
        reports = reports ??
            (alasanLaporan != null
                ? alasanLaporan.map((r) => PostReport(reason: r)).toList()
                : []);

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

  /// Jumlah seluruh komentar (termasuk reply)
  int get commentCount => comments.length;

  /// Getter apakah postingan dilaporkan aktif
  bool get dilaporkan => alasanLaporan.isNotEmpty;

  /// Jumlah laporan aktif
  int get jumlahLaporan => alasanLaporan.length;

  Post copyWith({
    String? id,
    AppUser? author,
    String? text,
    int? likeCount,
    bool? isLiked,
    List<Comment>? comments,
    DateTime? createdAt,
    List<String>? alasanLaporan,
    List<PostReport>? reports,
  }) {
    return Post(
      id: id ?? this.id,
      author: author ?? this.author,
      text: text ?? this.text,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? List.from(this.comments),
      createdAt: createdAt ?? this.createdAt,
      reports: reports ??
          (alasanLaporan != null
              ? alasanLaporan.map((r) => PostReport(reason: r)).toList()
              : this.reports.map((r) => r.copyWith()).toList()),
    );
  }
}
