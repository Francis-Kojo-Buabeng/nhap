import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/data/bundled/bundled_data.dart';
import 'package:nhap/domain/models/knowledge_pack.dart';
import 'package:nhap/features/sos/match_guides.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<KnowledgePack> guides;
  setUpAll(() async => guides = await BundledData().knowledgePacks);

  for (final (text, ids) in [
    ('She is BLEEDING badly', ['heavy_bleeding']),
    ('bitten by a snake', ['snake_bite_or_poisoning']),
    ('high blood  pressure', ['high_blood_pressure']),
    ('blood pressure and bleeding', ['heavy_bleeding', 'high_blood_pressure']),
    ('pregnant with a fever', ['labour_has_started', 'child_with_fever']),
    ('a photo of wheat', <String>[]),
    ('', <String>[]),
  ]) {
    test('"$text" finds $ids', () {
      expect(matchGuides(text, guides).map((g) => g.id), ids);
    });
  }
}
