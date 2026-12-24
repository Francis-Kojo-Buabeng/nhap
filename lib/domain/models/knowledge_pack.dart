import 'package:nhap/domain/models/map_reader.dart';

/// The first-aid guide groups.
enum KnowledgeCategory implements WireEnum {
  healthConditions('Health Conditions'),
  injuries('Injuries'),
  maternalAndChild('Maternal & Child'),
  bitesAndPoisoning('Bites & Poisoning');

  const KnowledgeCategory(this.wireValue);

  @override
  final String wireValue;
}

/// A first-aid guide: `knowledge_packs/{packId}`.
class KnowledgePack {
  KnowledgePack({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required List<String> steps,
    required Map<String, String> audioAssets,
    required this.updatedAt,
  }) : steps = List.unmodifiable(steps),
       audioAssets = Map.unmodifiable(audioAssets);

  factory KnowledgePack.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final reader = MapReader(map, 'KnowledgePack');
    return KnowledgePack(
      id: id,
      category: reader.enumValue('category', KnowledgeCategory.values),
      title: reader.string('title'),
      summary: reader.string('summary'),
      steps: reader.stringList('steps'),
      audioAssets: reader.stringMap('audioAssets'),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The Firestore document ID.
  final String id;
  final KnowledgeCategory category;
  final String title;
  final String summary;
  final List<String> steps;

  /// Bundled asset path by language code. A missing code means no audio file.
  final Map<String, String> audioAssets;

  /// Shown as "last updated", and used to pick the newer of the bundled and
  /// saved copies.
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'category': category.wireValue,
    'title': title,
    'summary': summary,
    'steps': steps,
    'audioAssets': audioAssets,
    'updatedAt': updatedAt,
  };
}
