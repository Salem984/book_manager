import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../services/book_repository.dart';

/// Shared state: every screen reads the books from here.
class BookStore extends ChangeNotifier {
  BookStore(this._repository);

  final BookRepository _repository;
  List<Book> _books = [];
  Future<void>? _loading;

  List<Book> get books => List.unmodifiable(_books);
  Future<void>? get loading => _loading;

  Book? byId(String id) {
    for (final book in _books) {
      if (book.id == id) return book;
    }
    return null;
  }

  void load() {
    final future = _fetchAll();
    // FutureBuilder shows the error; this avoids an "unhandled" report
    // if the request fails before the first frame is built.
    future.ignore();
    _loading = future;
    notifyListeners();
  }

  Future<void> _fetchAll() async {
    _books = await _repository.getAll();
    notifyListeners();
  }

  Future<void> refreshOne(String id) async {
    _replace(await _repository.getOne(id));
  }

  Future<void> add(Book book) async {
    final created = await _repository.create(book);
    _books = [..._books, created];
    notifyListeners();
  }

  Future<void> update(Book book) async {
    _replace(await _repository.update(book));
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    _books = _books.where((b) => b.id != id).toList();
    notifyListeners();
  }

  void _replace(Book book) {
    _books = [for (final b in _books) b.id == book.id ? book : b];
    notifyListeners();
  }
}
