import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/loan_partner.dart';
import '../../data/repository/loan_repository.dart';
import 'what_to_bring_screen.dart';

/// Loads the brand or bank from [repository] and opens [WhatToBringScreen].
class WhatToBringLoader extends StatefulWidget {
  const WhatToBringLoader({
    super.key,
    required this.repository,
    required this.partnerName,
    this.upfrontPayment,
  });

  final LoanRepository repository;

  /// The brand of a vehicle or the name of a loan offer, such as "WEGO".
  final String partnerName;

  /// What the driver pays at the showroom, in US dollars. Required for a
  /// brand and not used for a bank.
  final double? upfrontPayment;

  @override
  State<WhatToBringLoader> createState() => _WhatToBringLoaderState();
}

class _WhatToBringLoaderState extends State<WhatToBringLoader> {
  late Future<LoanPartner> _partner = _fetch();

  Future<LoanPartner> _fetch() =>
      widget.repository.fetchLoanPartner(name: widget.partnerName);

  @override
  void didUpdateWidget(WhatToBringLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.partnerName != widget.partnerName) _partner = _fetch();
  }

  void _retry() {
    setState(() {
      _partner = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<LoanPartner>(
      future: _partner,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final partner = snapshot.data;
        if (partner == null) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(backgroundColor: Colors.white),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.whatToBringLoadError),
                  TextButton(
                    onPressed: _retry,
                    child: Text(l10n.whatToBringRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return WhatToBringScreen(
          partner: partner,
          upfrontPayment: widget.upfrontPayment,
        );
      },
    );
  }
}
