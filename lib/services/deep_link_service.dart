import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../screens/post_detail_screen.dart';

/// Helper dan Parser untuk Deep Linking B-Care Community
class DeepLinkHelper {
  static const String appDomain = 'b-care-4c41d.web.app';
  static const String customScheme = 'bcare';

  /// Format link share resmi (Universal Link / Android App Link)
  static String buildPostUrl(String postId) {
    return 'https://$appDomain/community/post/$postId';
  }

  /// Format custom scheme alternatif
  static String buildCustomSchemeUrl(String postId) {
    return '$customScheme://community/post/$postId';
  }

  /// Mengekstrak postId dari URL / URI string
  static String? extractPostId(String rawUrl) {
    if (rawUrl.isEmpty) return null;
    try {
      final uri = Uri.parse(rawUrl);

      // 1. Custom scheme: bcare://community/post/{postId}
      if (uri.scheme == customScheme) {
        if (uri.host == 'community') {
          final segments = uri.pathSegments;
          if (segments.length >= 2 && segments[0] == 'post') {
            return segments[1];
          }
        }
      }

      // 2. Universal / App Link: https://b-care-4c41d.web.app/community/post/{postId}
      if (uri.host == appDomain ||
          uri.host == 'www.$appDomain' ||
          uri.host == 'bcare.app' ||
          uri.host == 'www.bcare.app') {
        final segments = uri.pathSegments;
        if (segments.length >= 3 &&
            segments[0] == 'community' &&
            segments[1] == 'post') {
          return segments[2];
        }
      }

      // 3. Path langsung: /community/post/{postId}
      if (uri.path.startsWith('/community/post/')) {
        final segments = uri.pathSegments;
        if (segments.length >= 3 &&
            segments[0] == 'community' &&
            segments[1] == 'post') {
          return segments[2];
        }
      }

      // 4. Regex fallback untuk pola /post/{id}
      final regExp = RegExp(r'(?:/community)?/post/([a-zA-Z0-9_\-]+)');
      final match = regExp.firstMatch(rawUrl);
      if (match != null) {
        return match.group(1);
      }
    } catch (_) {}
    return null;
  }

  /// Navigasi langsung ke detail postingan berdasarkan rawUrl / postId
  static void handleDeepLinkUrl(BuildContext context, String rawUrl) {
    final postId = extractPostId(rawUrl);
    if (postId == null || postId.isEmpty) return;

    navigateToPost(context, postId);
  }

  /// Buka halaman detail postingan, dengan pengecekan ketersediaan post
  static void navigateToPost(BuildContext context, String postId) {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    final post = postProvider.getPostById(postId);

    if (post != null) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PostDetailScreen(postId: post.id),
        ),
      );
    } else {
      // Jika postId tidak ditemukan, buka PostDetailScreen dengan ID tersebut
      // sehingga layar menampilkan "Postingan tidak ditemukan"
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PostDetailScreen(postId: postId),
        ),
      );
    }
  }
}
