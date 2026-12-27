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

  factory DriverStory.fromJson(Map<String, dynamic> json) => DriverStory(
    id: json['id'] as String,
    title: LocalizedText.fromJson(json['title']),
    source: LocalizedText.fromJson(json['source']),
    duration: json['duration'] as String,
    thumbnail: json['thumbnailUrl'] as String,
    videoUrl: json['videoUrl'] as String?,
  );

  final String id;
  final LocalizedText title;

  /// Who posted the video and the vehicle, such as "ONiON · EV moto".
  final LocalizedText source;
  final String duration;

  final String thumbnail;

  /// YouTube, Facebook or TikTok link. Null shows "Coming soon" on tap.
  final String? videoUrl;
}
