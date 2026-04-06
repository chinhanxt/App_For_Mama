import 'package:flutter/material.dart';

import '../core/state/app_controller.dart';
import '../core/state/app_scope.dart';
import 'theme/app_theme.dart';
import 'widgets/main_shell.dart';

class MyAccountingApp extends StatelessWidget {
  const MyAccountingApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: MaterialApp(
        title: 'Mama',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const MainShell(),
      ),
    );
  }
}
