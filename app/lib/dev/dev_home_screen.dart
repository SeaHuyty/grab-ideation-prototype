import 'package:flutter/material.dart';

import '../core/locale/locale_controller.dart';
import '../features/test_drive/data/repository/test_drive_repository.dart';
import '../features/test_drive/presentation/screens/test_drive_events_screen.dart';
import '../l10n/l10n.dart';
import '../shared/ui/language_toggle.dart';

/// Temporary start page. Delete it once the real Home screen (M.01) is merged.
class DevHomeScreen extends StatelessWidget {
  const DevHomeScreen({
    super.key,
    required this.localeController,
    required this.repository,
  });

  final LocaleController localeController;
  final TestDriveRepository repository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 24,
          children: [
            LanguageToggle(
              languageCode: localeController.value.languageCode,
              onChanged: (code) => localeController.change(Locale(code)),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TestDriveEventsScreen(repository: repository),
                ),
              ),
              child: Text(context.l10n.testDriveTitle),
            ),
          ],
        ),
      ),
    );
  }
}
