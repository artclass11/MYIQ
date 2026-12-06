import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myiq/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen renders the MYIQ practice dashboard', (tester) async {
    await tester.pumpWidget(const MyIQApp());
    await tester.pumpAndSettle();

    expect(find.text('MYIQ'), findsOneWidget);
    expect(find.text('Reasoning practice'), findsOneWidget);
    expect(find.text('Choose a focus'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}
