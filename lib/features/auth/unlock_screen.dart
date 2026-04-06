import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/friendly_ui.dart';
import '../../core/state/app_scope.dart';

class UnlockScreen extends StatefulWidget {
  const UnlockScreen({super.key});

  @override
  State<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends State<UnlockScreen> {
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppPalette.peach, Color(0xFFFFF0C8)],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(
                    Icons.lock_open_rounded,
                    size: 44,
                    color: AppPalette.warmInk,
                  ),
                ),
                const SizedBox(height: 20),
                Text('Mở app thôi', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  'Nhập mã mở app để tiếp tục ghi sổ cho ngày hôm nay.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                SoftCard(
                  child: Column(
                    children: [
                      StatusBanner(
                        message: controller.errorMessage,
                        error: controller.errorMessage.isNotEmpty,
                      ),
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        onSubmitted: controller.unlock,
                        decoration: const InputDecoration(
                          labelText: 'Mã mở app',
                          hintText: 'Nhập mã PIN',
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => controller.unlock(_pinController.text),
                        child: const Text('Mở ngay'),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: controller.signOut,
                        child: const Text('Dùng tài khoản khác'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
