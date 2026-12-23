import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nhap/main.dart';

void main() {
  testWidgets('App launches and shows bottom navigation bar',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: NhapApp()));
    await tester.pumpAndSettle();

    // All four tab labels are present in the navigation bar.
    expect(find.text('Home'), findsAtLeast(1));
    expect(find.text('SOS'), findsAtLeast(1));
    expect(find.text('My Care'), findsAtLeast(1));
    expect(find.text('Profile'), findsAtLeast(1));
  });
}
