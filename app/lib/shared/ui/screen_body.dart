import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Scrollable page content with the standard margins under an AppHeader.
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        8,
        AppTheme.pageMargin,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      child: child,
    );
  }
}
