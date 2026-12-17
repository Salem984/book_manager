// A minimal REST server for the app. Run it with: dart run server/server.dart
//
//   GET    /books        list
//   GET    /books/{id}   one
//   POST   /books        create
//   PUT    /books/{id}   update
//   DELETE /books/{id}   delete
import 'dart:convert';
import 'dart:io';

final File _file = File.fromUri(Platform.script.resolve('books.json'));
final List<Map<String, dynamic>> _books = [];
int _nextId = 1;

Future<void> main() async {
  _load();
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  stdout.writeln('Server running on http://localhost:8080/books');

  await for (final request in server) {
    try {
      await _handle(request);
    } on FormatException {
      await _send(request, HttpStatus.badRequest, {'error': 'Invalid JSON'});
    } catch (e) {
      stderr.writeln(e);
      await _send(request, HttpStatus.internalServerError, {'error': '$e'});
    }
  }
}

Future<void> _handle(HttpRequest request) async {
  // CORS headers, needed when the app runs in Chrome.
  request.response.headers
    ..add('Access-Control-Allow-Origin', '*')
    ..add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
    ..add('Access-Control-Allow-Headers', 'Content-Type');

  final method = request.method;
  if (method == 'OPTIONS') return _send(request, HttpStatus.noContent);

  final path = request.uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (path.isEmpty || path.first != 'books' || path.length > 2) {
    return _send(request, HttpStatus.notFound, {'error': 'Not found'});
  }

  if (path.length == 1) {
    if (method == 'GET') return _send(request, HttpStatus.ok, _books);
    if (method == 'POST') {
      final book = await _readBook(request);
      if (book == null) return _invalid(request);
      book['id'] = '${_nextId++}';
      _books.add(book);
      _save();
      return _send(request, HttpStatus.created, book);
    }
  } else {
    final index = _books.indexWhere((b) => b['id'] == path[1]);
    if (index == -1) {
      return _send(request, HttpStatus.notFound, {'error': 'Book not found'});
    }
    if (method == 'GET') return _send(request, HttpStatus.ok, _books[index]);
    if (method == 'PUT') {
      final book = await _readBook(request);
      if (book == null) return _invalid(request);
      book['id'] = path[1];
      _books[index] = book;
      _save();
      return _send(request, HttpStatus.ok, book);
    }
    if (method == 'DELETE') {
      _books.removeAt(index);
      _save();
      return _send(request, HttpStatus.noContent);
    }
  }
  return _send(request, HttpStatus.methodNotAllowed, {'error': 'Not allowed'});
}

/// Returns null if the body is not a valid book.
Future<Map<String, dynamic>?> _readBook(HttpRequest request) async {
  final body = jsonDecode(await utf8.decoder.bind(request).join());
  if (body is! Map<String, dynamic> ||
      body['title'] is! String ||
      body['author'] is! String ||
      body['year'] is! int ||
      body['isRead'] is! bool) {
    return null;
  }
  return {
    'title': body['title'],
    'author': body['author'],
    'year': body['year'],
    'isRead': body['isRead'],
  };
}

Future<void> _invalid(HttpRequest request) =>
    _send(request, HttpStatus.badRequest, {'error': 'Invalid book'});

Future<void> _send(HttpRequest request, int status, [Object? body]) async {
  request.response.statusCode = status;
  if (body != null) {
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(body));
  }
  await request.response.close();
}

void _load() {
  if (!_file.existsSync()) return;
  final data = jsonDecode(_file.readAsStringSync()) as Map<String, dynamic>;
  _nextId = data['nextId'] as int;
  _books.addAll((data['books'] as List).cast<Map<String, dynamic>>());
}

void _save() {
  _file.writeAsStringSync(jsonEncode({'nextId': _nextId, 'books': _books}));
}
