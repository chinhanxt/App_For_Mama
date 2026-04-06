import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/friendly_ui.dart';
import '../../core/config/app_config.dart';
import '../../core/state/app_scope.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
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
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppPalette.peach,
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    size: 46,
                    color: AppPalette.coral,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Chào mừng bạn quay lại',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  'Đăng nhập một lần bằng tài khoản Firebase, sau đó mình sẽ mở bằng mã PIN nhé.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBanner(
                        message: controller.errorMessage,
                        error: controller.errorMessage.isNotEmpty,
                      ),
                      Text(
                        'Tài khoản chủ quán',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppConfig.ownerEmail,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Mật khẩu Firebase',
                          hintText: 'Nhập mật khẩu để đăng nhập',
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.isBusy
                            ? null
                            : () => controller.signIn(_passwordController.text),
                        child: Text(
                          controller.isBusy ? 'Đang vào...' : 'Đăng nhập',
                        ),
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
