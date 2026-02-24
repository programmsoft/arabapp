import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arab_tili_app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('App opens main dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const ArabicLearnerApp());
    await tester.pumpAndSettle();

    expect(find.text('Arab Tili Pro'), findsWidgets);
    expect(find.text('Bosh sahifa'), findsOneWidget);
  });
}
