import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'back_button.dart';

/// A white app bar with a back button and a centered [title].
class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SimpleAppBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.text,
      centerTitle: true,
      toolbarHeight: 44,
      leading: const AppBackButton(),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }
}
