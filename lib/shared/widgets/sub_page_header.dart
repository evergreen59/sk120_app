import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'back_button.dart';

/// Header for pages that are shell tab roots but can also be entered from
/// Control as a pushed destination: circular back button, large prototype
/// title, optional subtitle and trailing widgets (status badge, actions).
///
/// On narrow windows (below the shell's mobile breakpoint) the trailing
/// widgets stack below the heading instead of sharing the row: a Row hands
/// its non-flex children unbounded width, so the trailing widgets cannot wrap
/// and would overflow.
class SubPageHeader extends StatelessWidget {
  const SubPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.fallbackLocation = '/control',
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// Shell location used by the back button when nothing can be popped.
  final String fallbackLocation;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final titleContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 26,
            height: 1.15,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    );
    Widget content = titleContent;
    if (trailing != null) {
      content = LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 600) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleContent,
                const SizedBox(height: 6),
                Align(alignment: Alignment.centerRight, child: trailing!),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleContent),
              trailing!,
            ],
          );
        },
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SubPageBackButton(fallbackLocation: fallbackLocation),
        const SizedBox(width: 10),
        Expanded(child: content),
      ],
    );
  }
}
