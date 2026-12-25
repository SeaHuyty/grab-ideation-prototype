import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/ui/app_header.dart';
import '../../../../shared/ui/feedback.dart';
import '../../../../shared/ui/screen_body.dart';
import '../../data/models/driver_story.dart';
import '../../data/models/test_drive_event.dart';
import '../../data/repository/test_drive_repository.dart';
import '../widgets/driver_story_card.dart';
import '../widgets/evs_for_you_card.dart';
import '../widgets/listen_button.dart';
import '../widgets/poster_carousel.dart';
import 'test_drive_details_screen.dart';

/// Figma M.10
class TestDriveEventsScreen extends StatefulWidget {
  const TestDriveEventsScreen({
    super.key,
    required this.repository,
    this.onOpenEvsForYou,
  });

  final TestDriveRepository repository;

  /// Opens "EVs for you" (M.04). Shows "Coming soon" until that screen exists.
  final VoidCallback? onOpenEvsForYou;

  @override
  State<TestDriveEventsScreen> createState() => _TestDriveEventsScreenState();
}

class _TestDriveEventsScreenState extends State<TestDriveEventsScreen> {
  late Future<(List<TestDriveEvent>, List<DriverStory>)> _data = _load();

  Future<(List<TestDriveEvent>, List<DriverStory>)> _load() =>
      (widget.repository.getEvents(), widget.repository.getStories()).wait;

  void _comingSoon() => showMessage(context, context.l10n.testDriveComingSoon);

  void _openEvent(TestDriveEvent event) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TestDriveDetailsScreen(event: event),
      ),
    );
  }

  void _openStory(DriverStory story) {
    final url = story.videoUrl;
    if (url == null) {
      _comingSoon();
    } else {
      openExternal(context, Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the Figma font and colors whatever theme the app uses.
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppHeader(title: context.l10n.testDriveHeader),
        body: FutureBuilder(
          future: _data,
          builder: (context, snapshot) {
            if (snapshot.hasError) return _error();
            final data = snapshot.data;
            if (data == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return _content(data.$1, data.$2);
          },
        ),
      ),
    );
  }

  Widget _content(List<TestDriveEvent> events, List<DriverStory> stories) {
    return ScreenBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  context.l10n.testDriveTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    height: 1.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              ListenButton(onTap: _comingSoon),
            ],
          ),
          EvsForYouCard(onTap: widget.onOpenEvsForYou ?? _comingSoon),
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text(context.l10n.testDriveNoEvents)),
            )
          else
            PosterCarousel(events: events, onTap: _openEvent),
          if (stories.isNotEmpty) ...[
            Text(
              context.l10n.testDriveStories,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // Makes all the cards as tall as the tallest one.
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    for (final story in stories)
                      DriverStoryCard(
                        story: story,
                        onTap: () => _openStory(story),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _error() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.testDriveLoadError),
          TextButton(
            onPressed: () => setState(() => _data = _load()),
            child: Text(context.l10n.testDriveRetry),
          ),
        ],
      ),
    );
  }
}
