import 'package:flutter/services.dart';
import 'package:xml/xml.dart';

import '../model/quran_ayah_model.dart';
import '../model/quran_surah_model.dart';

class QuranLocalData {
  Future<List<QuranSurahModel>>? _surahsFuture;

  Future<List<QuranSurahModel>> loadSurahs() {
    return _surahsFuture ??= _readSurahs().catchError(
      (Object error) {
        _surahsFuture = null;
        throw error;
      },
    );
  }

  Future<List<QuranSurahModel>> _readSurahs() async {
    const xmlPath = 'assets/data/quran/quran-uthmani.xml';

    final xmlString = await rootBundle.loadString(xmlPath);
    final document = XmlDocument.parse(xmlString);

    final surahElements = document.findAllElements('sura');

    final surahs = surahElements.map((surahElement) {
      final number = int.parse(surahElement.getAttribute('index')!);
      final name = surahElement.getAttribute('name')!;

      final ayahs = surahElement.findElements('aya').map((ayahElement) {
        return QuranAyahModel(
          number: int.parse(ayahElement.getAttribute('index')!),
          text: ayahElement.getAttribute('text')!,
        );
      }).toList();

      return QuranSurahModel(
        number: number,
        name: name,
        ayahs: ayahs,
      );
    }).toList();

    return surahs;
  }
}