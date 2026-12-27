import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the current app language and remembers it after a restart.
/// Khmer's language code is `km`, not `kh`.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController([super.value = english]);

  static const english = Locale('en');
  static const khmer = Locale('km');
  static const _key = 'language_code';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_key) == khmer.languageCode) value = khmer;
  }

  Future<void> change(Locale locale) async {
    value = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}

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
