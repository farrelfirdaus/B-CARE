import 'package:flutter_test/flutter_test.dart';
import 'package:b_care/services/moderation_rules.dart';
import 'package:b_care/models/community_report.dart';
import 'package:b_care/models/post.dart';

void main() {
  group('ModerationRules Tests', () {
    test('Carmenita SADARI story passes as safe without false positive', () {
      const carmenitaStory =
          'Awalnya aku takut banget buat SADARI sendiri, apalagi periksa ke dokter. Tapi makin ditunda, makin cemas. Akhirnya aku beranikan diri, dan berhasil melakukan SADARI dengan tenang. Ternyata tidak semenakutkan yang dibayangkan.';

      final result = ModerationRules.checkContent(carmenitaStory);
      expect(result.isSafe, isTrue);
      expect(result.isFlagged, isFalse);
      expect(result.isBlocked, isFalse);
      expect(result.isReview, isFalse);
    });

    test('Promosi dan penjualan terdeteksi sebagai blocked', () {
      final samples = [
        'Halo teman-teman, aku jual obat herbal bagus banget wa.me/628123456789',
        'Beli sekarang mumpung lagi diskon murah',
        'Hubungi 081234567890 untuk pemesanan obat',
        'Kunjungi link kami di https://bit.ly/obatkanker',
      ];

      for (final sample in samples) {
        final result = ModerationRules.checkContent(sample);
        expect(result.isBlocked, isTrue, reason: 'Failed on: $sample');
        expect(result.severity, equals('blocked'));
        expect(result.category, equals('promosi'));
      }
    });

    test('Kata kasar dan ujaran kebencian terdeteksi sebagai blocked', () {
      final samples = [
        'Dasar anjing bikin emosi aja',
        'Jangan percaya orang goblok itu',
        'Bajingan sekali perilakunya',
      ];

      for (final sample in samples) {
        final result = ModerationRules.checkContent(sample);
        expect(result.isBlocked, isTrue, reason: 'Failed on: $sample');
        expect(result.severity, equals('blocked'));
        expect(result.category, equals('kata_kasar'));
      }
    });

    test('Klaim medis menyesatkan terdeteksi sebagai review', () {
      final samples = [
        'Kanker payudara pasti sembuh dengan doa saja',
        'Bisa sembuh tanpa dokter sama sekali',
        'Tidak perlu kemoterapi cukup minum jamu ini',
        'Obat herbal menyembuhkan kanker dalam seminggu',
        'Dijamin sembuh total tanpa operasi',
      ];

      for (final sample in samples) {
        final result = ModerationRules.checkContent(sample);
        expect(result.isReview, isTrue, reason: 'Failed on: $sample');
        expect(result.severity, equals('review'));
        expect(result.category, equals('klaim_medis'));
      }
    });
  });

  group('CommunityReport Model Tests', () {
    test('toMap and defaults test', () {
      final report = CommunityReport(
        id: 'post_1_user_1',
        postId: 'post_1',
        source: 'user',
        reportedBy: 'user_1',
        category: 'promosi',
        reason: 'Promosi produk',
        severity: 'review',
      );

      expect(report.isPending, isTrue);
      expect(report.status, equals('pending'));

      final map = report.toMap();
      expect(map['postId'], equals('post_1'));
      expect(map['source'], equals('user'));
      expect(map['reportedBy'], equals('user_1'));
      expect(map['severity'], equals('review'));
      expect(map['status'], equals('pending'));
    });
  });

  group('Post moderationStatus Tests', () {
    test('Default moderationStatus is visible', () {
      final post = Post(id: 'p1', text: 'Halo');
      expect(post.moderationStatus, equals('visible'));
      expect(post.isVisible, isTrue);
      expect(post.isHeld, isFalse);
    });

    test('Held post has isHeld true and isVisible false', () {
      final post = Post(id: 'p2', text: 'Halo', moderationStatus: 'held');
      expect(post.moderationStatus, equals('held'));
      expect(post.isHeld, isTrue);
      expect(post.isVisible, isFalse);
    });
  });
}
