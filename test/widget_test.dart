import 'package:flutter_test/flutter_test.dart';

import 'package:virtual_garage/main.dart';

void main() {
  testWidgets('App starts on the vehicle list', (WidgetTester tester) async {
    await tester.pumpWidget(const VirtualGarage());

    expect(find.text('Your Vehicles'), findsOneWidget);
  });
}
