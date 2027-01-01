import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../../data/models/vehicle_details.dart';
import '../../data/repository/payment_options_repository.dart';
import '../../data/repository/vehicle_repository.dart';
import 'vehicle_list_screen.dart';

/// Loads the vehicles from [repository] and opens [VehicleListScreen].
class VehicleListLoader extends StatefulWidget {
  const VehicleListLoader({
    super.key,
    required this.repository,
    required this.loanRepository,
    this.initialType = VehicleType.tukTuk,
    this.header,
    this.paymentOptionsRepository,
  });

  final VehicleRepository repository;
  final LoanRepository loanRepository;
  final VehicleType initialType;

  /// Passed on to [VehicleListScreen.header].
  final Widget? header;

  /// Passed on to [VehicleListScreen.paymentOptionsRepository].
  final PaymentOptionsRepository? paymentOptionsRepository;

  @override
  State<VehicleListLoader> createState() => _VehicleListLoaderState();
}

class _VehicleListLoaderState extends State<VehicleListLoader> {
  late Future<List<VehicleDetails>> _vehicles = widget.repository
      .fetchVehicles();

  void _retry() {
    setState(() {
      _vehicles = widget.repository.fetchVehicles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<VehicleDetails>>(
      future: _vehicles,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final vehicles = snapshot.data;
        if (vehicles == null) {
          final l10n = AppLocalizations.of(context);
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
                  Text(l10n.vehicleListLoadError),
                  TextButton(
                    onPressed: _retry,
                    child: Text(l10n.vehicleListRetry),
                  ),
                ],
              ),
            ),
          );
        }

        return VehicleListScreen(
          repository: widget.repository,
          loanRepository: widget.loanRepository,
          vehicles: vehicles,
          initialType: widget.initialType,
          header: widget.header,
          paymentOptionsRepository: widget.paymentOptionsRepository,
        );
      },
    );
  }
}
