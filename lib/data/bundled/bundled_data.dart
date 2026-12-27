import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:nhap/domain/models/emergency_number.dart';
import 'package:nhap/domain/models/facility.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';

/// Reads the copies that ship inside the app, for a first launch with no
/// internet. A broken file throws: tests in `test/assets/` catch that before
/// release.
class BundledData {
  BundledData({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  // `late final` parses each file once, and only when it is needed.
  late final Future<List<Facility>> facilities = _list(
    'facilities',
    'facilities',
    Facility.fromMap,
  );

  late final Future<List<KnowledgePack>> knowledgePacks = _list(
    'knowledge_packs',
    'knowledgePacks',
    KnowledgePack.fromMap,
  );

  late final Future<EmergencyNumberList> emergencyNumbers = _load(
    'emergency_numbers',
  ).then(EmergencyNumberList.fromMap);

  Future<List<T>> _list<T>(
    String file,
    String key,
    T Function(Map<String, dynamic> map, {required String id}) fromMap,
  ) async {
    final items = (await _load(file))[key] as List<dynamic>;
    return List.unmodifiable([
      for (final item in items.cast<Map<String, dynamic>>())
        fromMap(item, id: item['id'] as String),
    ]);
  }

  Future<Map<String, dynamic>> _load(String file) async =>
      jsonDecode(await _bundle.loadString('assets/data/$file.json'))
          as Map<String, dynamic>;
}
