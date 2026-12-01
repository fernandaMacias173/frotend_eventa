import 'package:flutter_test/flutter_test.dart';

import 'package:eventaflex/main.dart';

void main() {
  testWidgets('App muestra titulo EventaFlex', (WidgetTester tester) async {
    await tester.pumpWidget(const EventaFlexApp());
    expect(find.text('EventaFlex'), findsOneWidget);
  });
}
