import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';

/// Back control for pages nested under a [StatefulShellRoute] branch.
///
/// Desktop platforms have no system back gesture/button, so every sub-page
/// must provide an explicit way back. A sub-page can also be entered without
/// anything beneath it in the navigation stack (deep link, restored window
/// state), where plain `Navigator.maybePop` would be a no-op; in that case
/// the button navigates to [fallbackLocation] instead.
///
/// Styled as the prototype's circular glass back button.
class SubPageBackButton extends StatelessWidget {
  const SubPageBackButton({super.key, required this.fallbackLocation});

  /// Shell location used when there is nothing left to pop.
  final String fallbackLocation;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: '返回',
    icon: const Icon(Icons.chevron_left_rounded),
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(fallbackLocation);
      }
    },
    style: IconButton.styleFrom(
      backgroundColor: AppColors.surface,
      side: const BorderSide(color: AppColors.border),
      shape: const CircleBorder(),
    ),
  );
}
