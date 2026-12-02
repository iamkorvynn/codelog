import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/codelog_controller.dart';
import 'services/database_helper.dart';
import 'services/flutter_notification_gateway.dart';
import 'services/problem_repository.dart';
import 'services/reminder_service.dart';
import 'services/settings_repository.dart';
import 'services/topic_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dbHelper = DatabaseHelper();
  final controller = CodeLogController(
    problemRepository: ProblemRepository(dbHelper),
    topicRepository: TopicRepository(dbHelper),
    settingsRepository: SettingsRepository(dbHelper),
    reminderService: ReminderService(FlutterNotificationGateway()),
  );
  await controller.initialize();

  runApp(CodeLogApp(controller: controller));
}
