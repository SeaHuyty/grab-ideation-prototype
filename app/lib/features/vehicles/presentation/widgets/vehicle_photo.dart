import 'package:flutter/material.dart';

import '../../../loans/data/models/vehicle.dart';
import '../../../loans/presentation/widgets/loan_colors.dart';

/// The photo of [vehicle], or an icon for its type if the photo is missing.
class VehiclePhoto extends StatelessWidget {
  const VehiclePhoto({
    super.key,
    required this.vehicle,
    required this.height,
    this.width,
  });

  final Vehicle vehicle;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      vehicle.imageAsset,
      width: width,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: vehicle.name,
      errorBuilder: (_, _, _) => SizedBox(
        width: width,
        height: height,
        child: Icon(
          switch (vehicle.type) {
            VehicleType.tukTuk => Icons.electric_rickshaw,
            VehicleType.motorbike => Icons.two_wheeler,
            VehicleType.car => Icons.directions_car,
          },
          size: height * 0.65,
          color: LoanColors.darkGreen,
          semanticLabel: vehicle.name,
        ),
      ),
    );
  }
}
