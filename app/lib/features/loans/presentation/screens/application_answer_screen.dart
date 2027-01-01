import 'package:flutter/material.dart';

import 'package:grab_driver/l10n/app_localizations.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import 'package:grab_driver/shared/ui/back_button.dart';
import 'package:grab_driver/shared/ui/primary_button.dart';

import '../../data/models/loan_application.dart';

/// What the app says for a rejection, in the driver's language. Matches the
/// preview staff see in the admin portal.
String rejectionMessage(AppLocalizations l10n, Rejection rejection) {
  final document = l10n.documentName(
    (rejection.document ?? DriverDocumentKind.drivingLicence).name,
  );
  return switch (rejection.reason) {
    RejectionReason.documentExpired => l10n.rejectionDocumentExpired(document),
    RejectionReason.documentNotVerified => l10n.rejectionDocumentNotVerified(
      document,
    ),
    RejectionReason.paymentTooHigh => l10n.rejectionPaymentTooHigh,
    RejectionReason.notEnoughHistory => l10n.rejectionNotEnoughHistory,
    // Explained only by the note.
    RejectionReason.other => '',
  };
}

/// An application that isn't approved: still waiting for Grab, or rejected.
class ApplicationAnswerScreen extends StatelessWidget {
  /// The driver goes home; the Switch & Save card there shows the status,
  /// and they get a message when Grab answers.
  const ApplicationAnswerScreen.pending({super.key}) : rejection = null;

  const ApplicationAnswerScreen.rejected({super.key, required this.rejection});

  /// Null while Grab is still checking.
  final Rejection? rejection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rejection = this.rejection;
    final message = rejection == null ? '' : rejectionMessage(l10n, rejection);
    final note = rejection?.note?.trim() ?? '';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(
          l10n.applicationApprovedTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 16),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: rejection == null
                            ? AppColors.offerNotice
                            : AppColors.missedBackground,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        rejection == null
                            ? Icons.hourglass_top_rounded
                            : Icons.info_outline_rounded,
                        size: 36,
                        color: rejection == null
                            ? AppColors.orange
                            : AppColors.missedText,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      rejection == null
                          ? l10n.applicationPendingHeadline
                          : l10n.applicationRejectedHeadline,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (rejection == null)
                      Text(
                        l10n.applicationPendingBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.mutedText,
                        ),
                      ),
                    if (message.isNotEmpty)
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: AppColors.text,
                        ),
                      ),
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGrey,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          note,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
              child: PrimaryButton(
                label: l10n.applicationBackToHome,
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
