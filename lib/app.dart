import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/codelog_controller.dart';
import 'theme/codelog_theme.dart';

/// Root MaterialApp widget for CodeLog.
class CodeLogApp extends StatelessWidget {
  const CodeLogApp({
    super.key,
    required this.controller,
  });

  final CodeLogController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CodeLog',
      debugShowCheckedModeBanner: false,
      theme: CodeLogTheme.dark(),
      home: HomeShell(controller: controller),
    );
  }
}
