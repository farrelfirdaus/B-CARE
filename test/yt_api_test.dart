import 'package:flutter/services.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void test() {
  final controller = YoutubePlayerController.fromVideoId(
    videoId: 'abc',
    autoPlay: false,
    params: const YoutubePlayerParams(
      showControls: true,
      showFullscreenButton: true,
      strictRelatedVideos: true,
      enableCaption: false,
    ),
  );

  controller.listen((value) {
    if (value.playerState == PlayerState.ended) {
      print('ended');
    }
    if (value.hasError) {
      print(value.error);
    }
  });

  controller.seekTo(seconds: 0);
  controller.playVideo();
  controller.pauseVideo();
  controller.stopVideo();
  controller.close();
}
