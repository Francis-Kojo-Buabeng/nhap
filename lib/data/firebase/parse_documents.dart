import 'package:flutter/foundation.dart';
import 'package:nhap/data/firebase/document_store.dart';

/// Turns documents into models, skipping any that are broken, so one bad
/// document cannot empty a whole list.
List<T> parseDocuments<T>(
  List<StoredDocument> documents,
  T Function(StoredDocument document) parse,
) {
  final parsed = <T>[];
  for (final document in documents) {
    try {
      parsed.add(parse(document));
    } on FormatException catch (error) {
      // Safe to log: the message names the field, never its value.
      debugPrint('Skipped a document. ${error.message}');
    }
  }
  return parsed;
}
