# Book Manager

A small Flutter app to manage a personal list of books. You can add, view, edit and delete books, mark them as read, sort them by title or year, and switch to dark mode.

## Data option: A (REST API)

The app uses the `http` package with a small server of our own (`server/server.dart`). The server saves books in `server/books.json`, so data stays after a restart.

| Operation | Request |
|---|---|
| Create | `POST /books` |
| Read all | `GET /books` |
| Read one | `GET /books/{id}` |
| Update | `PUT /books/{id}` |
| Delete | `DELETE /books/{id}` |

## How to run

First time only, inside the project folder:

```bash
flutter create .        # adds the platform folders
flutter pub get
```

Start the server in one terminal and keep it open:

```bash
dart run server/server.dart
```

Run the app in a second terminal:

```bash
flutter run
```

- Chrome, Windows and the Android emulator work with the default address.
- On a real phone (same Wi-Fi), pass the computer's IP:
  `flutter run --dart-define=API_URL=http://192.168.1.10:8080`

## How to run the tests

```bash
flutter test
```

The tests do not need the server.

## Project structure

```
lib/
  models/     Book (fromJson, toJson)
  services/   BookRepository (all HTTP requests)
  state/      BookStore, SettingsStore (ChangeNotifier)
  screens/    list, detail, form, settings, drawer
server/       REST server
test/         tests
```

## Saved settings

Dark mode and sort order are saved with `shared_preferences`.

## Screenshots

| List | Form | Detail |
|---|---|---|
| ![List](screenshots/list.png) | ![Form](screenshots/form.png) | ![Detail](screenshots/detail.png) |

| Loading or error | Empty |
|---|---|
| ![Error](screenshots/error.png) | ![Empty](screenshots/empty.png) |

## Reflection

**Hardest part:** keeping the list, detail and form screens in agreement. The solution was one shared `BookStore` that changes its list only after the server confirms the operation.

**What I would improve:** add search, book cover images, and offline caching.
