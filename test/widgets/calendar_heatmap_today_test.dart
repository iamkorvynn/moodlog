import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/widgets/calendar_heatmap.dart';

void main() {
  testWidgets('CalendarHeatmap marks today in Semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    final today = DateTime(2026, 11, 25);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CalendarHeatmap(
              month: DateTime(2026, 11, 1),
              entries: const [],
              settings: AppSettings(),
              today: today,
              onMonthChanged: (_) {},
              onDaySelected: (_) {},
            ),
          ),
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('2026-11-25 (today): no check-in'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('2026-11-24: no check-in'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
