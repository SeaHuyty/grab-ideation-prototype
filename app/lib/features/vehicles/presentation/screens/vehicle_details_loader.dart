import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../../data/models/vehicle_details.dart';
import '../../data/repository/payment_options_repository.dart';
import '../../data/repository/vehicle_repository.dart';
import 'vehicle_details_screen.dart';

/// Loads a vehicle from [repository] and opens [VehicleDetailsScreen] with it.
class VehicleDetailsLoader extends StatefulWidget {
  const VehicleDetailsLoader({
    super.key,
    required this.repository,
    required this.loanRepository,
    required this.vehicleId,
    this.paymentOptionsRepository,
  });

  final VehicleRepository repository;
  final LoanRepository loanRepository;
  final String vehicleId;

  /// Passed on to [VehicleDetailsScreen.paymentOptionsRepository].
  final PaymentOptionsRepository? paymentOptionsRepository;

  @override
  State<VehicleDetailsLoader> createState() => _VehicleDetailsLoaderState();
}

class _VehicleDetailsLoaderState extends State<VehicleDetailsLoader> {
  late Future<VehicleDetails> _details = _fetch();

  Future<VehicleDetails> _fetch() =>
      widget.repository.fetchVehicleDetails(vehicleId: widget.vehicleId);

  @override
  void didUpdateWidget(VehicleDetailsLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicleId != widget.vehicleId) _details = _fetch();
  }

  void _retry() {
    setState(() {
      _details = _fetch();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<VehicleDetails>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final details = snapshot.data;
        if (details == null) {
          final l10n = AppLocalizations.of(context);
          // Trying again does not help if the vehicle does not exist.
          final isUnknown = snapshot.error is UnknownVehicleException;
          return Scaffold(
            backgroundColor: Colors.white,
            appBar: AppBar(
              backgroundColor: Colors.white,
              leading: const AppBackButton(),
            ),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isUnknown
                        ? l10n.vehicleDetailsUnknown
                        : l10n.vehicleDetailsLoadError,
                    textAlign: TextAlign.center,
                  ),
                  if (!isUnknown)
                    TextButton(
                      onPressed: _retry,
                      child: Text(l10n.vehicleDetailsRetry),
                    ),
                ],
              ),
            ),
          );
        }

        return VehicleDetailsScreen(
          loanRepository: widget.loanRepository,
          details: details,
          paymentOptionsRepository: widget.paymentOptionsRepository,
        );
      },
    );
  }
}
