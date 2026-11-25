import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/utils/date_utils.dart';

void main() {
  group('MoodDateUtils matrix tests', () {
    for (var month = 1; month <= 12; month++) {
      test('formats and parses dateKey for month $month', () {
        final dt = DateTime(2026, month, 15);
        final key = MoodDateUtils.formatDateKey(dt);
        expect(MoodDateUtils.parseDateKey(key), dt);
        expect(MoodDateUtils.monthYearLabel(dt), contains('2026'));
        expect(MoodDateUtils.shortDateLabel(dt), contains('15'));
      });
    }

    for (var weekday = 1; weekday <= 7; weekday++) {
      test('returns distinct short and full labels for ISO weekday $weekday', () {
        final short = MoodDateUtils.weekdayShortLabel(weekday);
        final full = MoodDateUtils.weekdayFullLabel(weekday);
        expect(short.length, 3);
        expect(full.startsWith(short), isTrue);
      });
    }

    for (final offset in [-3, -2, -1, 0, 1, 2, 3]) {
      test('relativeDayLabel handles offset $offset days from anchor', () {
        final anchor = DateTime(2026, 11, 25);
        final target = MoodDateUtils.addDays(anchor, offset);
        final label = MoodDateUtils.relativeDayLabel(target, now: anchor);
        if (offset == 0) {
          expect(label, 'Today');
        } else if (offset == -1) {
          expect(label, 'Yesterday');
        } else if (offset == 1) {
          expect(label, 'Tomorrow');
        } else {
          expect(label, MoodDateUtils.fullDateLabel(target));
        }
      });
    }
  });
}
