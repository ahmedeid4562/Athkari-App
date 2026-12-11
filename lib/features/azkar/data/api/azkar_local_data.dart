import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/azkar_model.dart';

class AzkarLocalData {
  static const String _filePath = 'assets/data/azkar/azkar.json';

  static const List<String> _categories = [
    'morning',
    'evening',
    'after_prayer',
    'sleep',
    'waking',
    'general',
  ];

  Future<List<AzkarModel>> getAzkar(String categoryId) async {
    if (!_categories.contains(categoryId)) {
      throw FormatException('قسم الأذكار "$categoryId" غير معروف.');
    }

    try {
      final response = await rootBundle.loadString(_filePath);

      if (response.trim().isEmpty) {
        throw const FormatException('ملف الأذكار فارغ.');
      }

      final decodedData = jsonDecode(response);

      if (decodedData is! Map<String, dynamic>) {
        throw const FormatException('تنسيق ملف الأذكار غير صحيح.');
      }

      final categoryData = decodedData[categoryId];

      if (categoryData == null) {
        throw FormatException('قسم الأذكار "$categoryId" غير موجود.');
      }

      if (categoryData is! List) {
        throw FormatException('بيانات قسم "$categoryId" غير صحيحة.');
      }

      final azkar = <AzkarModel>[];
      final usedIds = <int>{};

      for (var index = 0; index < categoryData.length; index++) {
        final item = categoryData[index];

        if (item is! Map<String, dynamic>) {
          throw FormatException(
            'بيانات الذكر رقم ${index + 1} غير صحيحة.',
          );
        }

        final zekr = AzkarModel.fromJson(item);

        if (zekr.id <= 0) {
          throw FormatException(
            'رقم الذكر في القسم "$categoryId" غير صحيح.',
          );
        }

        if (!usedIds.add(zekr.id)) {
          throw FormatException(
            'رقم الذكر ${zekr.id} مكرر في القسم "$categoryId".',
          );
        }

        if (zekr.text.trim().isEmpty) {
          throw FormatException(
            'نص الذكر رقم ${zekr.id} فارغ.',
          );
        }

        if (zekr.repeat <= 0) {
          throw FormatException(
            'عدد تكرار الذكر رقم ${zekr.id} غير صحيح.',
          );
        }

        if (zekr.reference.trim().isEmpty ||
            zekr.reference == 'غير محدد') {
          throw FormatException(
            'مصدر الذكر رقم ${zekr.id} غير محدد.',
          );
        }

        azkar.add(zekr);
      }

      return azkar;
    } on FlutterError {
      throw Exception('ملف الأذكار غير موجود: $_filePath');
    } on FormatException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('حدث خطأ أثناء تحميل الأذكار: $e');
    }
  }
}
