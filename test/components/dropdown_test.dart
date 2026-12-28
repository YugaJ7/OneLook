import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onelook/components/widgets/dropdown/dropdown.dart';

void main() {
  late RxString selected;

  Future<void> openDropdown(WidgetTester tester) async {
    selected = 'Weekends'.obs;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: CustomDropdown(
          label: 'Frequency',
          options: const ['Everyday', 'Weekdays', 'Weekends'],
          selected: selected,
        ),
      ),
    ));
    await tester.tap(find.text('Weekends'));
    await tester.pumpAndSettle();
  }

  testWidgets('closing the list keeps the choice', (tester) async {
    await openDropdown(tester);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(selected.value, 'Weekends');
    expect(find.text('Everyday'), findsNothing);
  });

  testWidgets('tapping an option selects it', (tester) async {
    await openDropdown(tester);
    await tester.tap(find.text('Weekdays'));
    await tester.pumpAndSettle();
    expect(selected.value, 'Weekdays');
    expect(find.text('Everyday'), findsNothing);
  });
}
