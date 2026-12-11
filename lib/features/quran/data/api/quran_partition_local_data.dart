import 'package:flutter/services.dart';
import 'package:xml/xml.dart';

import '../model/quran_partition_model.dart';

class QuranPartitionLocalData {
  static const String _xmlPath = 'assets/data/quran/quran-data.xml';

  Future<XmlDocument>? _documentFuture;

  Future<XmlDocument> _loadDocument() {
    return _documentFuture ??= _readDocument().catchError(
      (Object error) {
        _documentFuture = null;
        throw error;
      },
    );
  }

  Future<XmlDocument> _readDocument() async {
    final xmlString = await rootBundle.loadString(_xmlPath);
    return XmlDocument.parse(xmlString);
  }

  List<QuranPartitionModel> _parseElements(
    XmlDocument document,
    String elementName,
  ) {
    return document.findAllElements(elementName).map((element) {
      final attributes = {
        for (final attribute in element.attributes)
          attribute.name.local: attribute.value,
      };

      return QuranPartitionModel.fromXml(attributes);
    }).toList();
  }

  Future<List<QuranPartitionModel>> loadJuzs() async {
    final document = await _loadDocument();
    return _parseElements(document, 'juz');
  }

  Future<List<QuranPartitionModel>> loadQuarters() async {
    final document = await _loadDocument();
    return _parseElements(document, 'quarter');
  }

  Future<List<QuranPartitionModel>> loadPages() async {
    final document = await _loadDocument();
    return _parseElements(document, 'page');
  }
}
