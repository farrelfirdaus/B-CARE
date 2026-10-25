import 'package:cloud_firestore/cloud_firestore.dart';

/// Data Model untuk entitas Laporan Komunitas pada koleksi `community_reports`
class CommunityReport {
  final String id;
  final String postId;
  final String source; // "auto" atau "user"
  final String reportedBy; // uid atau "system"
  final String category;
  final String reason; // Teks yang tampil di admin
  final String severity; // "blocked" atau "review"
  final String status; // "pending", "ignored", "removed"
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? resolvedBy;

  CommunityReport({
    required this.id,
    required this.postId,
    required this.source,
    required this.reportedBy,
    required this.category,
    required this.reason,
    required this.severity,
    this.status = 'pending',
    DateTime? createdAt,
    this.resolvedAt,
    this.resolvedBy,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isPending => status == 'pending';
  bool get isIgnored => status == 'ignored';
  bool get isRemoved => status == 'removed';
  bool get isBlocked => severity == 'blocked';
  bool get isReview => severity == 'review';

  factory CommunityReport.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    return CommunityReport(
      id: doc.id,
      postId: (data['postId'] as String?) ?? '',
      source: (data['source'] as String?) ?? 'user',
      reportedBy: (data['reportedBy'] as String?) ?? '',
      category: (data['category'] as String?) ?? '',
      reason: (data['reason'] as String?) ?? '',
      severity: (data['severity'] as String?) ?? 'review',
      status: (data['status'] as String?) ?? 'pending',
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      resolvedAt: data['resolvedAt'] is Timestamp
          ? (data['resolvedAt'] as Timestamp).toDate()
          : null,
      resolvedBy: data['resolvedBy'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'postId': postId,
      'source': source,
      'reportedBy': reportedBy,
      'category': category,
      'reason': reason,
      'severity': severity,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
      'resolvedBy': resolvedBy,
    };
  }

  CommunityReport copyWith({
    String? id,
    String? postId,
    String? source,
    String? reportedBy,
    String? category,
    String? reason,
    String? severity,
    String? status,
    DateTime? createdAt,
    DateTime? resolvedAt,
    String? resolvedBy,
  }) {
    return CommunityReport(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      source: source ?? this.source,
      reportedBy: reportedBy ?? this.reportedBy,
      category: category ?? this.category,
      reason: reason ?? this.reason,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolvedBy: resolvedBy ?? this.resolvedBy,
    );
  }
}
