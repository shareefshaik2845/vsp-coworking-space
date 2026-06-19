import 'package:flutter_test/flutter_test.dart';
import 'package:vsp_coworking_space/main.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const VspCoworkingApp());
    await tester.pumpAndSettle();
    expect(find.byType(VspCoworkingApp), findsOneWidget);
  });
}
