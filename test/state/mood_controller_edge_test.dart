import 'package:flutter_test/flutter_test.dart';
import 'package:moodlog/models/app_settings.dart';
import 'package:moodlog/models/mood_entry.dart';
import 'package:moodlog/models/mood_level.dart';
import 'package:moodlog/models/mood_tag.dart';
import 'package:moodlog/services/mood_repository.dart';
import 'package:moodlog/services/notification_service.dart';
import 'package:moodlog/state/mood_controller.dart';

class _FailingRepository implements MoodRepository {
  @override
  Future<void> init() async => throw StateError('disk failure');

  @override
  Future<MoodTag> addTag(String name, {DateTime? now}) =>
      throw UnimplementedError();

  @override
  Future<void> clearAllData() => throw UnimplementedError();

  @override
  Future<void> close() async {}

  @override
  Future<void> deleteCustomTag(String name) => throw UnimplementedError();

  @override
  Future<void> deleteEntryByDate(String dateKey) => throw UnimplementedError();

  @override
  Future<List<MoodEntry>> getAllEntries() => throw UnimplementedError();

  @override
  Future<MoodEntry?> getEntryByDate(String dateKey) =>
      throw UnimplementedError();

  @override
  Future<AppSettings> getSettings() => throw UnimplementedError();

  @override
  Future<List<MoodTag>> getTags() => throw UnimplementedError();

  @override
  Future<void> saveSettings(AppSettings settings) => throw UnimplementedError();

  @override
  Future<List<MoodEntry>> searchEntries({
    String query = '',
    int? moodFilter,
    String? tagFilter,
  }) => throw UnimplementedError();

  @override
  Future<MoodEntry> upsertEntry(MoodEntry entry) => throw UnimplementedError();
}

void main() {
  group('MoodController edge cases', () {
    test('captures repository load failure into errorMessage safely', () async {
      final controller = MoodController(
        repository: _FailingRepository(),
        notificationService: NoopNotificationService(),
      );
      await controller.load();

      expect(controller.isInitialized, isFalse);
      expect(controller.isLoading, isFalse);
      expect(controller.errorMessage, contains('disk failure'));
    });

    test('computeNextReminderDateTime rolls over Dec 31 night to Jan 1', () {
      final dec31 = DateTime(2026, 12, 31, 22, 30);
      final next = computeNextReminderDateTime(hour: 21, minute: 0, now: dec31);
      expect(next, DateTime(2027, 1, 1, 21, 0));
    });

    test('MoodLevel labels revert when blank passed to updateMoodLabel', () async {
      final controller = MoodController(
        repository: _InMemoryStub(),
        notificationService: NoopNotificationService(),
      );
      await controller.load();
      await controller.updateMoodLabel(2, 'Blue');
      expect(controller.settings.labelFor(MoodLevel.low), 'Blue');
      await controller.updateMoodLabel(2, '   ');
      expect(controller.settings.labelFor(MoodLevel.low), 'Low');
    });
  });
}

class _InMemoryStub implements MoodRepository {
  AppSettings _settings = AppSettings();
  @override
  Future<void> init() async {}
  @override
  Future<MoodTag> addTag(String name, {DateTime? now}) =>
      throw UnimplementedError();
  @override
  Future<void> clearAllData() async {}
  @override
  Future<void> close() async {}
  @override
  Future<void> deleteCustomTag(String name) async {}
  @override
  Future<void> deleteEntryByDate(String dateKey) async {}
  @override
  Future<List<MoodEntry>> getAllEntries() async => const [];
  @override
  Future<MoodEntry?> getEntryByDate(String dateKey) async => null;
  @override
  Future<AppSettings> getSettings() async => _settings;
  @override
  Future<List<MoodTag>> getTags() async => MoodTag.defaults();
  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
  }
  @override
  Future<List<MoodEntry>> searchEntries({
    String query = '',
    int? moodFilter,
    String? tagFilter,
  }) async => const [];
  @override
  Future<MoodEntry> upsertEntry(MoodEntry entry) => throw UnimplementedError();
}
