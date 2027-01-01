import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/ui/back_button.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/data/repository/loan_repository.dart';
import 'package:grab_driver/shared/ui/app_colors.dart';
import '../../data/models/vehicle_details.dart';
import '../../data/repository/payment_options_repository.dart';
import '../../data/repository/vehicle_repository.dart';
import '../widgets/brand_filter.dart';
import '../widgets/vehicle_card.dart';
import '../widgets/vehicle_type_toggle.dart';
import 'vehicle_details_loader.dart';

/// O.02C: lets a driver choose a vehicle, by type and brand.
class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({
    super.key,
    required this.repository,
    required this.loanRepository,
    required this.vehicles,
    this.initialType = VehicleType.tukTuk,
    this.header,
    this.paymentOptionsRepository,
  });

  /// Passed on to the vehicle details.
  final VehicleRepository repository;
  final LoanRepository loanRepository;

  /// The vehicles of every type.
  final List<VehicleDetails> vehicles;

  final VehicleType initialType;

  /// Shown above "Choose a vehicle", such as the Switch & Save cards.
  final Widget? header;

  /// Passed on to the vehicle details, to suggest a way to pay.
  final PaymentOptionsRepository? paymentOptionsRepository;

  @override
  State<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends State<VehicleListScreen> {
  late VehicleType _type = widget.initialType;

  /// Null shows all brands.
  String? _brand;

  void _selectType(VehicleType type) {
    if (type == _type) return;
    setState(() {
      _type = type;
      // The other types have other brands.
      _brand = null;
    });
  }

  void _openDetails(VehicleDetails details) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => VehicleDetailsLoader(
          repository: widget.repository,
          loanRepository: widget.loanRepository,
          vehicleId: details.vehicle.id,
          paymentOptionsRepository: widget.paymentOptionsRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ofType = widget.vehicles.where((v) => v.vehicle.type == _type);
    final brands = {for (final v in ofType) v.vehicle.brand}.toList();
    final shown = ofType.where(
      (v) => _brand == null || v.vehicle.brand == _brand,
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        centerTitle: true,
        toolbarHeight: 44,
        leading: const AppBackButton(),
        title: Text(switch (_type) {
          VehicleType.tukTuk => l10n.vehicleListTukTukTitle,
          VehicleType.motorbike => l10n.vehicleListScooterTitle,
          VehicleType.car => l10n.vehicleListCarTitle,
        }, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.header case final header?) ...[
                header,
                const SizedBox(height: 24),
              ],
              Text(
                l10n.vehicleListHeadline,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.vehicleListSubtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
              VehicleTypeToggle(selected: _type, onChanged: _selectType),
              const SizedBox(height: 12),
              BrandFilter(
                brands: brands,
                selected: _brand,
                onChanged: (brand) => setState(() => _brand = brand),
              ),
              const SizedBox(height: 4),
              for (final details in shown) ...[
                const SizedBox(height: 8),
                VehicleCard(
                  details: details,
                  onTap: () => _openDetails(details),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
