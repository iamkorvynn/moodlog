import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/notification_service.dart';
import 'services/sqflite_mood_repository.dart';
import 'state/mood_controller.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = MoodController(
    repository: SqfliteMoodRepository(),
    notificationService: LocalNotificationService(),
  );
  runApp(MoodLogApp(controller: controller));
}

/// Root MoodLog application widget.
class MoodLogApp extends StatefulWidget {
  const MoodLogApp({
    super.key,
    required this.controller,
  });

  final MoodController controller;

  @override
  State<MoodLogApp> createState() => _MoodLogAppState();
}

class _MoodLogAppState extends State<MoodLogApp> {
  @override
  void initState() {
    super.initState();
    if (!widget.controller.isInitialized && !widget.controller.isLoading) {
      widget.controller.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'MoodLog',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: widget.controller.settings.themePreference.toThemeMode(),
          home: HomeShell(controller: widget.controller),
        );
      },
    );
  }
}
