import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/book.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// All data access lives here. Widgets never call http directly.
class BookRepository {
  BookRepository({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? _defaultBaseUrl();

  final http.Client _client;
  final String _baseUrl;

  static const _headers = {'Content-Type': 'application/json'};
  static const _timeout = Duration(seconds: 8);

  static String _defaultBaseUrl() {
    const fromEnv = String.fromEnvironment('API_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    // The Android emulator reaches the computer through 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  Uri _uri([String? id]) => Uri.parse(
        id == null ? '$_baseUrl/books' : '$_baseUrl/books/$id',
      );

  Future<List<Book>> getAll() async {
    final response = await _send(() => _client.get(_uri()), 200);
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return data
        .map((item) => Book.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Book> getOne(String id) async {
    final response = await _send(() => _client.get(_uri(id)), 200);
    return _decodeBook(response);
  }

  Future<Book> create(Book book) async {
    final response = await _send(
      () => _client.post(_uri(),
          headers: _headers, body: jsonEncode(book.toJson())),
      201,
    );
    return _decodeBook(response);
  }

  Future<Book> update(Book book) async {
    final response = await _send(
      () => _client.put(_uri(book.id!),
          headers: _headers, body: jsonEncode(book.toJson())),
      200,
    );
    return _decodeBook(response);
  }

  Future<void> delete(String id) async {
    await _send(() => _client.delete(_uri(id)), 204);
  }

  // utf8.decode keeps Arabic text readable.
  Book _decodeBook(http.Response response) => Book.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );

  Future<http.Response> _send(
    Future<http.Response> Function() request,
    int expected,
  ) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } catch (_) {
      throw ApiException('Could not connect to the server.');
    }
    if (response.statusCode != expected) {
      throw ApiException('Request failed (code ${response.statusCode}).');
    }
    return response;
  }
}
