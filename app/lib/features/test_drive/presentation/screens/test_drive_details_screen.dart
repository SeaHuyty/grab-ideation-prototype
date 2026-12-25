import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/ui/app_header.dart';
import '../../../../shared/ui/feedback.dart';
import '../../../../shared/ui/outlined_card.dart';
import '../../../../shared/ui/screen_body.dart';
import '../../data/models/test_drive_event.dart';
import '../widgets/detail_row.dart';
import '../widgets/event_dates.dart';

/// Figma M.11
class TestDriveDetailsScreen extends StatelessWidget {
  const TestDriveDetailsScreen({super.key, required this.event});

  final TestDriveEvent event;

  @override
  Widget build(BuildContext context) {
    // Keeps the Figma font and colors whatever theme the app uses.
    return Theme(
      data: AppTheme.light(),
      child: Scaffold(
        appBar: AppHeader(title: context.l10n.testDriveDetailsHeader),
        body: ScreenBody(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(
                    event.poster,
                    fit: BoxFit.cover,
                    semanticLabel: event.title.of(context),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _details(context),
              _mapsButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(BuildContext context) {
    final l10n = context.l10n;
    final dates = formatEventDates(context, event);

    return OutlinedCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        spacing: 10,
        children: [
          DetailRow(l10n.testDrivePlace, event.place.of(context)),
          DetailRow(l10n.testDriveDates, '$dates · ${event.hours}'),
          DetailRow(l10n.testDriveModels, event.models.of(context)),
          if (event.bookingNeeded)
            DetailRow(l10n.testDriveBooking, l10n.testDriveBookingNeeded)
          else
            DetailRow(
              l10n.testDriveBooking,
              l10n.testDriveBookingNotNeeded,
              valueColor: AppColors.greenText,
            ),
          DetailRow(l10n.testDriveBring, event.bring.of(context)),
        ],
      ),
    );
  }

  /// Same place as in Figma, with a taller area to tap.
  Widget _mapsButton(BuildContext context) {
    return TextButton(
      onPressed: () => openExternal(context, event.mapsUri),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.green,
        minimumSize: const Size(0, 45),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(
          fontFamily: AppTheme.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text('${context.l10n.testDriveOpenMaps} ›'),
    );
  }
}
