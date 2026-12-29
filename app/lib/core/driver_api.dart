import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart' as config;

/// Calls the backend's `/drivers/me` routes as one driver, and returns the
/// `data` of each response.
class DriverApi {
  DriverApi({
    http.Client? client,
    this.baseUrl = config.apiUrl,
    this.driverId = config.driverId,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final String driverId;

  static const _timeout = Duration(seconds: 15);

  Future<Map<String, dynamic>> get(String path) =>
      _send(path, (uri) => _client.get(uri, headers: _headers));

  Future<Map<String, dynamic>> patch(String path, Map<String, Object?> body) =>
      _send(
        path,
        (uri) => _client.patch(uri, headers: _headers, body: jsonEncode(body)),
      );

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'X-Driver-Id': driverId,
  };

  Future<Map<String, dynamic>> _send(
    String path,
    Future<http.Response> Function(Uri uri) request,
  ) async {
    final uri = Uri.parse('$baseUrl/drivers/me$path');
    final response = await request(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}', uri);
    }
    // Khmer text needs UTF-8, whatever charset the header names.
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    return body['data'] as Map<String, dynamic>;
  }
}
