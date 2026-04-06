import 'package:flutter/widgets.dart';

import 'app_controller.dart';

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context, {bool listen = true}) {
    final AppScope? scope;
    if (listen) {
      scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    } else {
      scope = context.getElementForInheritedWidgetOfExactType<AppScope>()?.widget as AppScope?;
    }
    assert(scope != null, 'AppScope not found in context.');
    return scope!.notifier!;
  }
}
