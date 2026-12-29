import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config.dart';
import '../../../loans/data/models/vehicle.dart';
import '../../../loans/data/repository/loan_repository.dart';
import '../models/vehicle_details.dart';
import 'vehicle_content.dart';
import 'vehicle_repository.dart';

/// Loads the vehicles that staff manage in the admin portal, and adds the
/// photos, descriptions and rent offers kept in the app.
class ApiVehicleRepository implements VehicleRepository {
  ApiVehicleRepository({http.Client? client, this.baseUrl = apiUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _timeout = Duration(seconds: 15);

  @override
  Future<List<VehicleDetails>> fetchVehicles() async {
    final uri = Uri.parse('$baseUrl/drivers/vehicles');
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}', uri);
    }
    // Khmer text needs UTF-8, whatever charset the header names.
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    final byId = {
      for (final item in body['data'] as List)
        item['code'] as String: _fromJson(item as Map<String, dynamic>),
    };
    return [
      for (final id in vehicleContentById.keys) ?byId.remove(id),
      // The ones staff added later. The backend sorts them by name.
      ...byId.values,
    ];
  }

  @override
  Future<VehicleDetails> fetchVehicleDetails({
    required String vehicleId,
  }) async {
    final vehicles = await fetchVehicles();
    return vehicles.firstWhere(
      (details) => details.vehicle.id == vehicleId,
      orElse: () => throw UnknownVehicleException(vehicleId),
    );
  }

  static VehicleDetails _fromJson(Map<String, dynamic> json) {
    final id = json['code'] as String;
    final type = VehicleType.values.byName(json['type'] as String);
    final content = vehicleContentById[id];
    final general = generalDescription(type);
    return VehicleDetails(
      vehicle: Vehicle(
        id: id,
        name: json['name'] as String,
        brand: json['companyName'] as String,
        type: type,
        price: (json['priceUsd'] as num).toDouble(),
        imageAsset: content?.imageAsset ?? '',
      ),
      description: content?.description ?? general.en,
      khmerDescription: content?.khmerDescription ?? general.km,
      rangeKm: json['rangeKm'] as int,
      batteryKwh: (json['batteryKwh'] as num?)?.toDouble(),
      homeChargeHours: json['homeChargeHours'] as int?,
      fastChargeMinutes: json['fastChargeMinutes'] as int?,
      rentOffer: content?.rentOffer,
      buyOnly: content == null,
    );
  }
}
