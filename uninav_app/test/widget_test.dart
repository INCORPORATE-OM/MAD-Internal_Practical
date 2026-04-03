import 'package:flutter_test/flutter_test.dart';

import 'package:uninav_app/main.dart';

void main() {
  testWidgets('UniNav splash shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const UniNavApp());
    await tester.pump();
    expect(find.text('UniNav'), findsOneWidget);
  });
}
