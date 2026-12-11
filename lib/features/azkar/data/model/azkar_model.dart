class AzkarModel {
  final int id;
  final String text;
  final int repeat;
  final String reference;
  final String grade;
  final String virtue;

  const AzkarModel({
    required this.id,
    required this.text,
    required this.repeat,
    required this.reference,
    this.grade = '',
    this.virtue = '',
  });

  factory AzkarModel.fromJson(Map<String, dynamic> json) {
    return AzkarModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      text: json['text']?.toString() ?? '',
      repeat: (json['repeat'] as num?)?.toInt() ?? 1,
      reference: json['reference']?.toString() ?? 'غير محدد',
      grade: json['grade']?.toString() ?? '',
      virtue: json['virtue']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'repeat': repeat,
      'reference': reference,
      'grade': grade,
      'virtue': virtue,
    };
  }
}