import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/config/session_config.dart';
import 'package:b_care/services/auth_service.dart';

void main() {
  group('Session Timeout Configuration & AuthService Tests', () {
    test('kSessionTimeout konstan bernilai 5 menit', () {
      expect(kSessionTimeout, const Duration(minutes: 5));
      expect(kSessionTimeout.inMinutes, 5);
      expect(kSessionTimeout.inSeconds, 300);
    });

    test('AuthService.isLoggedIn bernilai false saat belum terautentikasi', () {
      expect(AuthService.isLoggedIn, isFalse);
    });
  });
}
