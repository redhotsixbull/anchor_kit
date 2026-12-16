import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('ExampleApp builds and lists the recipes', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('anchor_kit — recipes'), findsOneWidget);
    expect(find.text('Placement playground'), findsOneWidget);
    expect(find.text('Tooltip'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
