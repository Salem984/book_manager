import 'package:flutter/widgets.dart';

import 'book_store.dart';
import 'settings_store.dart';

/// Gives widgets access to BookStore and rebuilds them when it changes.
class BookScope extends InheritedNotifier<BookStore> {
  const BookScope({
    super.key,
    required BookStore store,
    required super.child,
  }) : super(notifier: store);

  static BookStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BookScope>()!.notifier!;

  /// For initState and callbacks: no rebuild subscription.
  static BookStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BookScope>()!.notifier!;
}

class SettingsScope extends InheritedNotifier<SettingsStore> {
  const SettingsScope({
    super.key,
    required SettingsStore settings,
    required super.child,
  }) : super(notifier: settings);

  static SettingsStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}
