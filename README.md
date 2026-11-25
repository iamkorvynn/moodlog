# MoodLog

A calm, local-only daily mood check-in and short journal app built with Flutter and Material 3.

## Features

- **Daily Check-In (1–5 Scale):** Log today's mood (Awful / Low / Okay / Good / Great) with distinct colors and icons, an optional journal note, and optional context tags (starter tags plus custom tags). Supports editing today's entry and adding/editing/deleting past days.
- **Streaks & Calendar Heatmap:** Tracks current and longest consecutive check-in streaks alongside an interactive monthly calendar heatmap colored by mood.
- **Weekly & Monthly Patterns:** Computes 7-day and 30-day averages, trend direction, best and worst days of the week, mood distribution, 7d/30d line chart, tag frequencies, and mood correlations (with tag vs. without tag).
- **Searchable Journal:** Browse all entries with live search across notes, tags, mood labels, and dates, plus mood and tag filters and one-tap copy.
- **Daily Reminders & Customization:** Local evening check-in notification (default 9:00 PM), customizable mood labels, light/dark/system warm peach theme, JSON & plain-text export, and clear-all reset.
- **100% Local-Only:** Zero accounts, zero telemetry, zero network calls, and starts completely empty with no demo data.

## Architecture

- `lib/models/` — `MoodLevel`, `MoodEntry`, `MoodTag`, `AppSettings`, and analytics summary models
- `lib/utils/` — `MoodDateUtils`, `StreakCalculator`, `PatternCalculator`, `CorrelationCalculator`, `StatsCalculator`, `ExportFormatter`
- `lib/services/` — `MoodRepository`, `SqfliteMoodRepository`, `InMemoryMoodRepository`, `NotificationService`
- `lib/state/` — `MoodController` (`ChangeNotifier`)
- `lib/theme/` — Material 3 warm peach/cream light theme and warm espresso dark theme
- `lib/widgets/` — Reusable selectors, calendar heatmap, custom-painted mood chart, weekday breakdown, distribution, and correlation tiles
- `lib/screens/` — `HomeShell`, `DashboardScreen`, `CheckInScreen`, `JournalScreen`, `PatternsScreen`, `SettingsScreen`

## Development

```bash
flutter pub get
flutter analyze
flutter test
JAVA_TOOL_OPTIONS="-Djava.net.preferIPv4Stack=true" flutter build apk --release
```
