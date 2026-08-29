import 'package:flutter/widgets.dart';

import 'app_controller.dart';

/// Provides a shared [AppController] to the widget tree and rebuilds
/// dependents whenever app state changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
  }

  /// Returns the controller, asserting it is present.
  static AppController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'No AppScope found in context.');
    return controller!;
  }
}
