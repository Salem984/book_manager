import 'package:flutter/material.dart';

import '../models/book.dart';
import '../state/scopes.dart';
import '../state/settings_store.dart';
import 'app_drawer.dart';
import 'book_detail_screen.dart';
import 'book_form_screen.dart';

class BookListScreen extends StatelessWidget {
  const BookListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = BookScope.of(context);
    final order = SettingsScope.of(context).sortOrder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Books'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: store.load,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add book',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BookFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<void>(
        future: store.loading,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 8),
                  Text('${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: store.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final books = [...store.books]..sort(
              (a, b) => order == SortOrder.year
                  ? a.year.compareTo(b.year)
                  : a.title.toLowerCase().compareTo(b.title.toLowerCase()),
            );
          if (books.isEmpty) {
            return const Center(child: Text('No books yet. Tap + to add one.'));
          }
          return ListView.builder(
            itemCount: books.length,
            itemBuilder: (context, index) => _BookTile(book: books[index]),
          );
        },
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  const _BookTile({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(book.isRead ? Icons.check_circle : Icons.book_outlined),
      title: Text(book.title),
      subtitle: Text('${book.author} • ${book.year}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookDetailScreen(bookId: book.id!)),
      ),
    );
  }
}
