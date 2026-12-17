import 'package:flutter/material.dart';

import '../models/book.dart';
import '../state/scopes.dart';

/// Creates a new book, or edits [book] when it is given.
class BookFormScreen extends StatefulWidget {
  const BookFormScreen({super.key, this.book});

  final Book? book;

  @override
  State<BookFormScreen> createState() => _BookFormScreenState();
}

class _BookFormScreenState extends State<BookFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.book?.title);
  late final _author = TextEditingController(text: widget.book?.author);
  late final _year = TextEditingController(text: widget.book?.year.toString());
  late bool _isRead = widget.book?.isRead ?? false;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _year.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  String? _validYear(String? value) {
    final year = int.tryParse(value?.trim() ?? '');
    final now = DateTime.now().year;
    if (year == null || year < 1 || year > now) {
      return 'Enter a year between 1 and $now';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final store = BookScope.read(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final book = Book(
      id: widget.book?.id,
      title: _title.text.trim(),
      author: _author.text.trim(),
      year: int.parse(_year.text.trim()),
      isRead: _isRead,
    );

    setState(() => _saving = true);
    try {
      if (widget.book == null) {
        await store.add(book);
      } else {
        await store.update(book);
      }
      if (mounted) navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book == null ? 'Add book' : 'Edit book'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: _required,
            ),
            TextFormField(
              controller: _author,
              decoration: const InputDecoration(labelText: 'Author'),
              validator: _required,
            ),
            TextFormField(
              controller: _year,
              decoration: const InputDecoration(labelText: 'Year'),
              keyboardType: TextInputType.number,
              validator: _validYear,
            ),
            SwitchListTile(
              title: const Text('I have read it'),
              value: _isRead,
              onChanged: (value) => setState(() => _isRead = value),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
