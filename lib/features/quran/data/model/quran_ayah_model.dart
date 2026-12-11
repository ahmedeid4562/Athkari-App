class QuranAyahModel {
  final int number;
  final String text;

  const QuranAyahModel({
    required this.number,
    required this.text,
  });

  factory QuranAyahModel.fromXml(Map<String, String> attributes) {
    final number = int.tryParse(attributes['index'] ?? '');
    final text = attributes['text'];

    if (number == null || number < 1 || text == null || text.isEmpty) {
      throw const FormatException('Invalid Quran ayah XML data');
    }

    return QuranAyahModel(
      number: number,
      text: text,
    );
  }
}
