<<<<<<< HEAD
=======
// ignore_for_file: avoid_print
>>>>>>> b9016aae1db9dfef4be607b2379184aa711444a9
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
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
