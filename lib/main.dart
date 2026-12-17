import 'package:flutter/material.dart';

import 'screens/book_list_screen.dart';
import 'services/book_repository.dart';
import 'state/book_store.dart';
import 'state/scopes.dart';
import 'state/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = SettingsStore();
  await settings.load();
  final books = BookStore(BookRepository())..load();
  runApp(BookApp(books: books, settings: settings));
}

class BookApp extends StatelessWidget {
  const BookApp({super.key, required this.books, required this.settings});

  final BookStore books;
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    // The scopes are above MaterialApp so pushed screens can reach them.
    return SettingsScope(
      settings: settings,
      child: BookScope(
        store: books,
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => MaterialApp(
            title: 'Book Manager',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorSchemeSeed: Colors.indigo),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.dark,
            ),
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const BookListScreen(),
          ),
        ),
      ),
    );
  }
}
