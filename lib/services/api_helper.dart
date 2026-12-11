import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../utils/messages.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Calls the API (HTTP GET) and returns the list stored under [listKey]
/// ("meals" or "drinks"). Returns an empty list when the API sends null.
Future<List<Map<String, dynamic>>> fetchList(String url, String listKey) async {
  try {
    final response =
    await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

    if (response.statusCode == 429) {
      throw const ApiException(Messages.tooManyRequests);
    }
    if (response.statusCode >= 500) {
      throw const ApiException(Messages.serverError);
    }
    if (response.statusCode != 200) {
      throw const ApiException(Messages.generic);
    }

    final decoded = jsonDecode(response.body);
    final items = decoded[listKey];
    if (items == null) return [];
    return List<Map<String, dynamic>>.from(items);
  } on ApiException {
    rethrow;
  } on SocketException {
    throw const ApiException(Messages.noInternet);
  } on http.ClientException {
    throw const ApiException(Messages.noInternet);
  } on TimeoutException {
    throw const ApiException(Messages.timeout);
  } catch (_) {
    throw const ApiException(Messages.unreadable);
  }
}