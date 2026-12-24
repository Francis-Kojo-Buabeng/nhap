import 'package:nhap/domain/models/map_reader.dart';

/// Which heading a guide sits under in the library, and how it is laid out.
enum KnowledgeKind implements WireEnum {
  /// Urgent. The warning comes before the steps.
  emergency('EMERGENCY'),

  /// Not urgent. The warning comes after the steps.
  information('INFORMATION');

  const KnowledgeKind(this.wireValue);

  @override
  final String wireValue;
}

/// The topic shown under a guide's title.
enum KnowledgeCategory implements WireEnum {
  healthConditions('Health Conditions'),
  injuries('Injuries'),
  maternalAndChild('Maternal & Child'),
  bitesAndPoisoning('Bites & Poisoning'),
  breathingAndAllergies('Breathing & Allergies'),
  emergencyProcedures('Emergency Procedures'),
  mentalHealth('Mental Health'),
  infectiousDiseases('Infectious Diseases'),
  climateConditions('Climate Conditions');

  const KnowledgeCategory(this.wireValue);

  @override
  final String wireValue;
}

/// One numbered step in a guide.
class GuideStep {
  const GuideStep({required this.title, required this.text});

  factory GuideStep.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'GuideStep');
    return GuideStep(
      title: reader.string('title'),
      text: reader.string('text'),
    );
  }

  /// One or two words, for example "Press".
  final String title;
  final String text;

  Map<String, dynamic> toMap() => {'title': title, 'text': text};
}

/// Where a guide's medical advice comes from.
class GuideSource {
  const GuideSource({required this.name, required this.url});

  factory GuideSource.fromMap(Map<String, dynamic> map) {
    final reader = MapReader(map, 'GuideSource');
    return GuideSource(name: reader.string('name'), url: reader.string('url'));
  }

  final String name;
  final String url;

  Map<String, dynamic> toMap() => {'name': name, 'url': url};
}

/// A first-aid guide: `knowledge_packs/{packId}`.
class KnowledgePack {
  KnowledgePack({
    required this.id,
    required this.kind,
    required this.sortOrder,
    required this.category,
    required this.title,
    required this.summary,
    required List<GuideStep> steps,
    required this.warningText,
    required List<GuideSource> sources,
    required List<String> keywords,
    required Map<String, String> audioAssets,
    required this.updatedAt,
  }) : steps = List.unmodifiable(steps),
       sources = List.unmodifiable(sources),
       keywords = List.unmodifiable(keywords),
       audioAssets = Map.unmodifiable(audioAssets);

  factory KnowledgePack.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final reader = MapReader(map, 'KnowledgePack');
    return KnowledgePack(
      id: id,
      kind: reader.enumValue('kind', KnowledgeKind.values),
      sortOrder: reader.integer('sortOrder'),
      category: reader.enumValue('category', KnowledgeCategory.values),
      title: reader.string('title'),
      summary: reader.string('summary'),
      steps: reader.mapList('steps').map(GuideStep.fromMap).toList(),
      warningText: reader.string('warningText'),
      sources: reader.mapList('sources').map(GuideSource.fromMap).toList(),
      keywords: reader.stringList('keywords'),
      audioAssets: reader.stringMap('audioAssets'),
      updatedAt: reader.date('updatedAt'),
    );
  }

  /// The Firestore document ID.
  final String id;
  final KnowledgeKind kind;

  /// Lowest first within a [kind], so the most urgent guides are at the top.
  final int sortOrder;
  final KnowledgeCategory category;
  final String title;
  final String summary;
  final List<GuideStep> steps;

  /// When to get medical help. Shown in the red box.
  final String warningText;
  final List<GuideSource> sources;

  /// Lower-case words that the "Describe the emergency" box looks for. This is
  /// a plain word match that suggests a guide. It does not diagnose.
  final List<String> keywords;

  /// Bundled asset path by language code. A missing code means no audio file.
  final Map<String, String> audioAssets;

  /// Shown as "last updated", and used to pick the newer of the bundled and
  /// saved copies.
  final DateTime updatedAt;

  /// The schema fields only, without the document ID.
  Map<String, dynamic> toMap() => {
    'kind': kind.wireValue,
    'sortOrder': sortOrder,
    'category': category.wireValue,
    'title': title,
    'summary': summary,
    'steps': [for (final step in steps) step.toMap()],
    'warningText': warningText,
    'sources': [for (final source in sources) source.toMap()],
    'keywords': keywords,
    'audioAssets': audioAssets,
    'updatedAt': updatedAt,
  };
}
