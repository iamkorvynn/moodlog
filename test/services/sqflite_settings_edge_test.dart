import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/services/sqflite_mood_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('SqfliteMoodRepository updates settings repeatedly without row conflicts', () async {
    final repo = SqfliteMoodRepository(
      databaseFactory: databaseFactoryFfi,
      dbPath: inMemoryDatabasePath,
    );
    await repo.init();

    await repo.saveSettings(AppSettings(reminderHour: 19, reminderMinute: 15));
    await repo.saveSettings(
      AppSettings(
        reminderHour: 22,
        reminderMinute: 45,
        moodLabels: {1: 'Heavy', 4: 'Bright'},
        themePreference: AppThemePreference.light,
      ),
    );

    final loaded = await repo.getSettings();
    expect(loaded.reminderHour, 22);
    expect(loaded.reminderMinute, 45);
    expect(loaded.labelFor(MoodLevel.awful), 'Heavy');
    expect(loaded.labelFor(MoodLevel.good), 'Bright');
    expect(loaded.themePreference, AppThemePreference.light);
    await repo.close();
  });
}
