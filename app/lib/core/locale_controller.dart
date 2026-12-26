import 'package:flutter/widgets.dart';

/// The app's language. Changing [value] rebuilds the app in that language.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController([super.value = const Locale('en')]);
}

/// Gives widgets below it access to the [LocaleController].
class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'No LocaleScope above this widget');
    return scope!.notifier!;
  }
}
