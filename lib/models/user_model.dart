/// Model Data Pengguna untuk Menu Profil B-Care
class UserModel {
  final String firstName;
  final String lastName;
  final String email;
  final int screeningHistoryCount;
  final double latestBmi;

  const UserModel({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.screeningHistoryCount,
    required this.latestBmi,
  });

  /// Nama lengkap gabungan nama depan & belakang
  String get fullName => '$firstName $lastName'.trim();

  /// Inisial 2 huruf untuk Avatar lingkaran (misal: "CL")
  String get initials {
    final first = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'C';
    final last = lastName.isNotEmpty ? lastName[0].toUpperCase() : 'L';
    return '$first$last';
  }

  /// Data bawaan awal sesuai desain Carmenita Lestari
  factory UserModel.initial() {
    return const UserModel(
      firstName: 'Carmenita',
      lastName: 'Lestari',
      email: 'hachuuu@gmail.com',
      screeningHistoryCount: 12,
      latestBmi: 21.5,
    );
  }

  UserModel copyWith({
    String? firstName,
    String? lastName,
    String? email,
    int? screeningHistoryCount,
    double? latestBmi,
  }) {
    return UserModel(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      screeningHistoryCount: screeningHistoryCount ?? this.screeningHistoryCount,
      latestBmi: latestBmi ?? this.latestBmi,
    );
  }
}
