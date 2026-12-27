import 'package:flutter/widgets.dart';

import '../../l10n/l10n.dart';

/// Text that comes from the data (not from the .arb files) in both languages.
class LocalizedText {
  const LocalizedText({required this.en, required this.km});

  factory LocalizedText.fromJson(dynamic json) =>
      LocalizedText(en: json['en'] as String, km: json['km'] as String);

  final String en;
  final String km;

  String of(BuildContext context) => context.isKhmer ? km : en;
}
