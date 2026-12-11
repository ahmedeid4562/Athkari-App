class QuranPartitionModel {
  final int index;
  final int surahNumber;
  final int ayahNumber;

  const QuranPartitionModel({
    required this.index,
    required this.surahNumber,
    required this.ayahNumber,
  });

  factory QuranPartitionModel.fromXml(
    Map<String, String> attributes,
  ) {
    final index = int.tryParse(attributes['index'] ?? '');
    final surahNumber = int.tryParse(attributes['sura'] ?? '');
    final ayahNumber = int.tryParse(attributes['aya'] ?? '');

    if (index == null ||
        surahNumber == null ||
        ayahNumber == null) {
      throw const FormatException(
        'Invalid Quran partition XML data',
      );
    }

    if (index < 1 ||
        surahNumber < 1 ||
        surahNumber > 114 ||
        ayahNumber < 1) {
      throw const FormatException(
        'Quran partition values are out of range',
      );
    }

    return QuranPartitionModel(
      index: index,
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
  }
}