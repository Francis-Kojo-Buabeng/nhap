import 'package:nhap/domain/models/knowledge_pack.dart';

/// Guides with a keyword in [text], in library order. This is a plain word
/// match. It does not diagnose, and [text] is never saved, sent or logged.
///
/// A keyword must start a word: "bleed" finds "bleeding", but "hot" does not
/// find "photo". The longest keywords go first and use up their words, so
/// "blood pressure" does not also find the bleeding guide through "blood".
List<KnowledgePack> matchGuides(String text, List<KnowledgePack> guides) {
  var remaining = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  final keywords = {for (final guide in guides) ...guide.keywords}.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  final found = <String>{};
  for (final keyword in keywords) {
    final pattern = RegExp('\\b${RegExp.escape(keyword)}');
    if (!pattern.hasMatch(remaining)) continue;
    found.add(keyword);
    remaining = remaining.replaceAll(pattern, ' ');
  }

  return guides.where((guide) => guide.keywords.any(found.contains)).toList()
    ..sort(
      (a, b) => a.kind == b.kind
          ? a.sortOrder.compareTo(b.sortOrder)
          : a.kind.index.compareTo(b.kind.index),
    );
}
