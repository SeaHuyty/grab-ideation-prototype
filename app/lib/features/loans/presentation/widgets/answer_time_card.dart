import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/highlight_card.dart';

/// When the driver can expect an answer.
class AnswerTimeCard extends StatelessWidget {
  const AnswerTimeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return HighlightCard(
      label: l10n.applicationSentAnswerIn,
      value: l10n.applicationSentToday,
      note: l10n.applicationSentMessage,
    );
  }
}
