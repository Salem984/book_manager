import 'package:flutter/material.dart';

import '../models/book.dart';
import '../state/scopes.dart';
import 'book_form_screen.dart';

class BookDetailScreen extends StatefulWidget {
  const BookDetailScreen({super.key, required this.bookId});

  final String bookId;

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late Future<void> _request;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _request = _fetch();
  }

  // GET one: fetch the latest version of this book.
  Future<void> _fetch() => BookScope.read(context).refreshOne(widget.bookId);

  Future<void> _delete(Book book) async {
    final store = BookScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete book?'),
        content: Text('"${book.title}" will be deleted permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    try {
      await store.delete(book.id!);
      if (mounted) navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = BookScope.of(context).byId(widget.bookId);

    return Scaffold(
      appBar: AppBar(title: const Text('Book details')),
      body: FutureBuilder<void>(
        future: _request,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done || _deleting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snapshot.error}'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => setState(() {
                      _request = _fetch();
                    }),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          if (book == null) {
            return const Center(child: Text('This book no longer exists.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(book.title,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Text('Author: ${book.author}'),
              Text('Year: ${book.year}'),
              Text('Status: ${book.isRead ? 'Read' : 'Not read yet'}'),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.edit),
                label: const Text('Edit'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookFormScreen(book: book),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.delete),
                label: const Text('Delete'),
                onPressed: () => _delete(book),
              ),
            ],
          );
        },
      ),
    );
  }
}
