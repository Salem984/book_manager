import 'dart:async';
import 'dart:convert';

import 'package:book_manager/main.dart';
import 'package:book_manager/models/book.dart';
import 'package:book_manager/services/book_repository.dart';
import 'package:book_manager/state/book_store.dart';
import 'package:book_manager/state/settings_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

BookStore storeWith(Future<http.Response> Function(http.Request) handler) {
  return BookStore(
    BookRepository(client: MockClient(handler), baseUrl: 'http://test'),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Book survives a toJson / fromJson round trip', () {
    const book = Book(id: '1', title: 'Dune', author: 'Herbert', year: 1965);
    final copy = Book.fromJson(book.toJson());

    expect(copy.id, '1');
    expect(copy.title, 'Dune');
    expect(copy.year, 1965);
    expect(copy.isRead, false);
  });

  test('BookStore stays correct after create, update and delete', () async {
    final store = storeWith((request) async {
      if (request.method == 'DELETE') return http.Response('', 204);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final status = request.method == 'POST' ? 201 : 200;
      return http.Response(jsonEncode({...body, 'id': '1'}), status);
    });

    await store.add(const Book(title: 'A', author: 'B', year: 2000));
    expect(store.books.single.title, 'A');

    await store.update(
      const Book(id: '1', title: 'C', author: 'B', year: 2000),
    );
    expect(store.byId('1')!.title, 'C');

    await store.delete('1');
    expect(store.books, isEmpty);
  });

  test('Sort order is saved and read back', () async {
    await SettingsStore().setSortOrder(SortOrder.year);
    final settings = SettingsStore();
    await settings.load();

    expect(settings.sortOrder, SortOrder.year);
  });

  testWidgets('shows loading, then the empty state', (tester) async {
    final response = Completer<http.Response>();
    final store = storeWith((_) => response.future)..load();

    await tester.pumpWidget(BookApp(books: store, settings: SettingsStore()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(http.Response('[]', 200));
    await tester.pumpAndSettle();
    expect(find.text('No books yet. Tap + to add one.'), findsOneWidget);
  });

  testWidgets('shows an error, and Retry loads the list', (tester) async {
    var calls = 0;
    final store = storeWith((_) async {
      calls++;
      return calls == 1
          ? http.Response('', 500)
          : http.Response('[]', 200);
    })..load();

    await tester.pumpWidget(BookApp(books: store, settings: SettingsStore()));
    await tester.pumpAndSettle();
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No books yet. Tap + to add one.'), findsOneWidget);
  });
}
