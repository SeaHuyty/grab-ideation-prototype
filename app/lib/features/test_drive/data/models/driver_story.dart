import '../../../../core/locale/localized_text.dart';

class DriverStory {
  const DriverStory({
    required this.id,
    required this.title,
    required this.source,
    required this.duration,
    required this.thumbnail,
    this.videoUrl,
  });

  final String id;
  final LocalizedText title;

  /// Who posted the video and the vehicle, such as "ONiON · EV moto".
  final LocalizedText source;
  final String duration;

  /// Asset path of the wide (16:9) cover picture.
  final String thumbnail;

  /// YouTube, Facebook or TikTok link. Null shows "Coming soon" on tap.
  final String? videoUrl;
}
