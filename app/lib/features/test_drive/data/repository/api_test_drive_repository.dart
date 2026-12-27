import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/config.dart';
import '../models/driver_story.dart';
import '../models/test_drive_event.dart';
import 'test_drive_repository.dart';

/// Loads the events and videos that staff manage in the admin portal.
class ApiTestDriveRepository implements TestDriveRepository {
  ApiTestDriveRepository({http.Client? client, this.baseUrl = apiUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  static const _timeout = Duration(seconds: 15);

  @override
  Future<List<TestDriveEvent>> getEvents() =>
      _getList('/drivers/test-drive-events', TestDriveEvent.fromJson);

  @override
  Future<List<DriverStory>> getStories() =>
      _getList('/drivers/ev-videos', DriverStory.fromJson);

  Future<List<T>> _getList<T>(
    String path,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final uri = Uri.parse('$baseUrl$path');
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}', uri);
    }
    // Khmer text needs UTF-8, whatever charset the header names.
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    return [
      for (final item in body['data'] as List)
        fromJson(item as Map<String, dynamic>),
    ];
  }
}
