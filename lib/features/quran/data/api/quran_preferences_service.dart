import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class QuranPreferencesService {
  static const String _lastSurahKey = 'quran_last_surah';
  static const String _lastAyahKey = 'quran_last_ayah';
  static const String _bookmarksKey = 'quran_bookmarks';

  Future<void> _bookmarkQueue = Future<void>.value();

  Future<void> saveLastPosition({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_lastSurahKey, surahNumber);
    await prefs.setInt(_lastAyahKey, ayahNumber);
  }

  Future<Map<String, int>?> getLastPosition() async {
    final prefs = await SharedPreferences.getInstance();

    final surah = prefs.getInt(_lastSurahKey);
    final ayah = prefs.getInt(_lastAyahKey);

    if (surah == null || ayah == null) {
      return null;
    }

    return {
      'surah': surah,
      'ayah': ayah,
    };
  }

  Future<List<Map<String, int>>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();

    final savedBookmarks = prefs.getStringList(_bookmarksKey) ?? [];
    final bookmarks = <Map<String, int>>[];

    for (final item in savedBookmarks) {
      try {
        final decoded = jsonDecode(item);

        if (decoded is! Map<String, dynamic>) continue;

        final surah = decoded['surah'];
        final ayah = decoded['ayah'];

        if (surah is! int || ayah is! int) continue;

        bookmarks.add({
          'surah': surah,
          'ayah': ayah,
        });
      } catch (error) {
        continue;
      }
    }

    return bookmarks;
  }

  Future<void> addBookmark({
    required int surahNumber,
    required int ayahNumber,
  }) {
    return _updateBookmarks((bookmarks) {
      final exists = bookmarks.any(
        (item) =>
            item['surah'] == surahNumber &&
            item['ayah'] == ayahNumber,
      );

      if (!exists) {
        bookmarks.add({
          'surah': surahNumber,
          'ayah': ayahNumber,
        });
      }
    });
  }

  Future<void> removeBookmark({
    required int surahNumber,
    required int ayahNumber,
  }) {
    return _updateBookmarks((bookmarks) {
      bookmarks.removeWhere(
        (item) =>
            item['surah'] == surahNumber &&
            item['ayah'] == ayahNumber,
      );
    });
  }

  Future<bool> isBookmarked({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final bookmarks = await getBookmarks();

    return bookmarks.any(
      (item) =>
          item['surah'] == surahNumber &&
          item['ayah'] == ayahNumber,
    );
  }

  Future<void> _updateBookmarks(
    void Function(List<Map<String, int>>) update,
  ) {
    final operation = _bookmarkQueue.then((_) async {
      final prefs = await SharedPreferences.getInstance();
      final bookmarks = await getBookmarks();

      update(bookmarks);

      final encoded = bookmarks.map(jsonEncode).toList();

      await prefs.setStringList(_bookmarksKey, encoded);
    });

    _bookmarkQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );

    return operation;
  }
}