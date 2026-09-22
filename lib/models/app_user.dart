/// Data Model untuk Pengguna B-Care Community
class AppUser {
  final String id;
  final String name;
  final String avatarUrl;

  AppUser({
    required this.id,
    required this.name,
    required this.avatarUrl,
  });

  /// Inisial 1-2 huruf untuk fallback CircleAvatar jika gambar gagal dimuat
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty || parts[0].isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
