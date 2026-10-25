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
    final clean = name.trim();
    if (clean.isEmpty) return 'BC';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    if (clean.toLowerCase() == 'carmenitalestari') {
      return 'CL';
    }
    return clean[0].toUpperCase();
  }
}
