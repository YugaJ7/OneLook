import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/components/design/design.dart';
import 'package:onelook/constants/app_color.dart';

import '../support/fakes.dart';

Future<void> _pump(WidgetTester tester, Widget child) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(child: child))));

void main() {
  setUp(setUpTestApp);

  group('AppButton', () {
    testWidgets('reports taps', (tester) async {
      var taps = 0;
      await _pump(tester, AppButton(label: 'Next', onPressed: () => taps++));
      await tester.tap(find.text('Next'));
      expect(taps, 1);
      expect(tester.getSize(find.byType(AppButton)).height, 56);
    });

    testWidgets('ignores taps while loading', (tester) async {
      var taps = 0;
      await _pump(tester,
          AppButton(label: 'Next', isLoading: true, onPressed: () => taps++));
      await tester.tap(find.text('Next'));
      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('is grey when inactive', (tester) async {
      await _pump(tester, const AppButton(label: 'Next', onPressed: null));
      final material = tester.widget<Material>(find.descendant(
          of: find.byType(AppButton), matching: find.byType(Material)));
      expect(material.color, AppColors.dustGrey);
    });
  });

  testWidgets('small controls have a 48 px touch area', (tester) async {
    await _pump(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [
        AppSmallButton(label: 'Add', onPressed: () {}),
        ChoicePill(label: 'Daily', selected: true, onTap: () {}),
        CheckCircle(checked: true, onChanged: (_) {}),
        AppSwitch(value: true, onChanged: (_) {}),
        CloseIconButton(onPressed: () {}),
      ]),
    );
    for (final type in [
      AppSmallButton,
      ChoicePill,
      CheckCircle,
      AppSwitch,
      CloseIconButton
    ]) {
      expect(tester.getSize(find.byType(type)).height, greaterThanOrEqualTo(48),
          reason: '$type');
    }
  });

  testWidgets('CheckCircle and AppSwitch report the opposite value',
      (tester) async {
    final values = <bool>[];
    await _pump(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [
        CheckCircle(checked: false, onChanged: values.add),
        AppSwitch(value: true, onChanged: values.add),
      ]),
    );
    await tester.tap(find.byType(CheckCircle));
    await tester.tap(find.byType(AppSwitch));
    expect(values, [true, false]);
  });

  testWidgets('ProgressRing shows the first bit of progress', (tester) async {
    await _pump(
        tester,
        const Column(
            children: [ProgressRing(value: 0), ProgressRing(value: .002)]));
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('1%'), findsOneWidget);
  });

  testWidgets('ProgressRing never claims 100% early and clamps',
      (tester) async {
    await _pump(
        tester,
        const Column(children: [
          ProgressRing(value: .999),
          ProgressRing(value: 1.7),
        ]));
    expect(find.text('99%'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('WheelPicker reports the value it is dragged to', (tester) async {
    int? selected;
    await _pump(
      tester,
      WheelPicker(
        itemCount: 10,
        labelBuilder: (i) => 'v$i',
        selectedIndex: 2,
        onChanged: (i) => selected = i,
      ),
    );
    await tester.drag(find.byType(WheelPicker), const Offset(0, -42));
    await tester.pumpAndSettle();
    expect(selected, 3);
  });

  testWidgets('a looping WheelPicker goes from the last value to the first',
      (tester) async {
    int? selected;
    await _pump(
      tester,
      WheelPicker(
        loops: true,
        itemCount: 60,
        labelBuilder: (i) => 'v$i',
        selectedIndex: 59,
        onChanged: (i) => selected = i,
      ),
    );
    await tester.drag(find.byType(WheelPicker), const Offset(0, -42));
    await tester.pumpAndSettle();
    expect(selected, 0);
    await tester.drag(find.byType(WheelPicker), const Offset(0, 84));
    await tester.pumpAndSettle();
    expect(selected, 58);
  });

  testWidgets('WheelPicker follows a selection made elsewhere', (tester) async {
    Widget picker(int index) => WheelPicker(
        itemCount: 50,
        labelBuilder: (i) => 'v$i',
        selectedIndex: index,
        onChanged: (_) {});
    await _pump(tester, picker(2));
    await _pump(tester, picker(40));
    await tester.pumpAndSettle();
    expect(find.text('v40'), findsOneWidget);
  });

  testWidgets('rows and tiles forward taps', (tester) async {
    final taps = <String>[];
    await _pump(
      tester,
      Column(mainAxisSize: MainAxisSize.min, children: [
        MenuRow(title: 'Goals', onTap: () => taps.add('row')),
        AppTile(title: 'Yoga', subtitle: '2h', onTap: () => taps.add('tile')),
        PlayPauseButton(isPlaying: true, onPressed: () => taps.add('pause')),
      ]),
    );
    await tester.tap(find.text('Goals'));
    await tester.tap(find.text('Yoga'));
    await tester.tap(find.byTooltip('Pause'));
    expect(taps, ['row', 'tile', 'pause']);
  });

  testWidgets('TopNav goes back', (tester) async {
    await _pump(tester, const SizedBox());
    tester.state<NavigatorState>(find.byType(Navigator)).push(MaterialPageRoute(
        builder: (_) => const Scaffold(body: TopNav(title: 'Activities'))));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Activities'), findsNothing);
  });

  testWidgets('ResultScreen fits a small phone', (tester) async {
    useScreenSize(tester, const Size(320, 568));
    var closed = false;
    await tester.pumpWidget(MaterialApp(
      home: ResultScreen(
        illustration: 'success',
        title: 'You have completed Breath Training',
        buttonLabel: 'Back to Daily Activities',
        onPressed: () {},
        onClose: () => closed = true,
        details: const Column(children: [
          NumberedRow(number: 1, text: 'Time'),
          NumberedRow(number: 2, text: 'Steps'),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Close'));
    expect(closed, isTrue);
  });
}
