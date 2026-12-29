import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/driver_api.dart';
import 'package:grab_driver/features/home/data/repository/api_home_repository.dart';
import 'package:grab_driver/features/loans/data/models/vehicle.dart';
import 'package:grab_driver/features/switch_save/data/models/fuel_type.dart';
import 'package:grab_driver/features/switch_save/data/repository/api_switch_save_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _driverId = '0b6a3f5e-8c1d-4f2a-9b3e-5d7c1a2e4f60';

/// A fake backend that answers [routes] ("METHOD /path") and records requests.
({MockClient client, List<http.Request> requests}) _backend(
  Map<String, (int, Object)> routes,
) {
  final requests = <http.Request>[];
  final client = MockClient((request) async {
    requests.add(request);
    final route = routes['${request.method} ${request.url.path}'];
    if (route == null) return http.Response('{}', 404);
    final (status, data) = route;
    return http.Response.bytes(
      utf8.encode(jsonEncode({'success': true, 'message': '', 'data': data})),
      status,
    );
  });
  return (client: client, requests: requests);
}

DriverApi _api(http.Client client) =>
    DriverApi(client: client, baseUrl: 'http://api.test', driverId: _driverId);

void main() {
  group('ApiSwitchSaveRepository', () {
    test('reads the Grab info, Khmer included', () async {
      final backend = _backend({
        'GET /drivers/me/grab-info': (
          200,
          {
            'name': 'Sok Dara',
            'khmerName': 'សុខ ដារ៉ា',
            'vehicleModel': 'TVS',
            'vehicleType': 'tukTuk',
            'fuelType': 'lpg',
            'kmPerDay': 90,
            'fuelSpendPerDay': 4.5,
            'earningsPerDay': 22,
          },
        ),
      });
      final repository = ApiSwitchSaveRepository(api: _api(backend.client));

      final info = await repository.fetchGrabAccountInfo();

      expect(info.khmerName, 'សុខ ដារ៉ា');
      expect(info.vehicleType, VehicleType.tukTuk);
      expect(info.fuelType, FuelType.lpg);
      expect(info.fuelSpendPerDay, 4.5);
      expect(info.earningsPerDay, 22.0);
      expect(backend.requests.single.headers['X-Driver-Id'], _driverId);
    });

    test('reads the savings estimate', () async {
      final backend = _backend({
        'GET /drivers/me/savings-estimate': (
          200,
          {
            'vehicleType': 'tukTuk',
            'fuelType': 'petrol',
            'kmPerDay': 90,
            'earnedPerDay': 22,
            'fuelPerDay': 6,
            'chargingPerDay': 1.5,
          },
        ),
      });
      final repository = ApiSwitchSaveRepository(api: _api(backend.client));

      final estimate = await repository.fetchSavingsEstimate();

      expect(estimate.fuelType, FuelType.petrol);
      expect(estimate.dailySaving, 4.5);
    });

    test('fails on an error status, such as an EV driver', () async {
      final backend = _backend({'GET /drivers/me/savings-estimate': (403, {})});
      final repository = ApiSwitchSaveRepository(api: _api(backend.client));

      expect(
        repository.fetchSavingsEstimate(),
        throwsA(isA<http.ClientException>()),
      );
    });
  });

  group('ApiSwitchSaveRepository.updateFuelSpend', () {
    test('sends the daily amount and reads the new estimate', () async {
      final backend = _backend({
        'PATCH /drivers/me/fuel-spend': (
          200,
          {
            'vehicleType': 'tukTuk',
            'fuelType': 'petrol',
            'kmPerDay': 90,
            'earnedPerDay': 22,
            'fuelPerDay': 7.5,
            'chargingPerDay': 1.5,
          },
        ),
      });
      final repository = ApiSwitchSaveRepository(api: _api(backend.client));

      final estimate = await repository.updateFuelSpend(7.5);

      final request = backend.requests.single;
      expect(jsonDecode(request.body), {'fuelSpendPerDay': 7.5});
      expect(request.headers['X-Driver-Id'], _driverId);
      expect(estimate.fuelPerDay, 7.5);
      expect(estimate.dailySaving, 6);
    });
  });

  group('ApiHomeRepository', () {
    test('reads the home summary', () async {
      final backend = _backend({
        'GET /drivers/me/home': (
          200,
          {
            'rating': 4.85,
            'isOnline': true,
            'vehicleType': 'car',
            'fuelType': 'electric',
          },
        ),
      });
      final repository = ApiHomeRepository(api: _api(backend.client));

      final summary = await repository.fetchHomeSummary();

      expect(summary.rating, 4.85);
      expect(summary.isOnline, isTrue);
      expect(summary.vehicleType, VehicleType.car);
      expect(summary.drivesEv, isTrue);
    });

    test('saves the online status', () async {
      final backend = _backend({
        'PATCH /drivers/me/status': (200, {'isOnline': true}),
      });
      final repository = ApiHomeRepository(api: _api(backend.client));

      await repository.setOnline(true);

      final request = backend.requests.single;
      expect(jsonDecode(request.body), {'isOnline': true});
      expect(request.headers['X-Driver-Id'], _driverId);
    });
  });
}
