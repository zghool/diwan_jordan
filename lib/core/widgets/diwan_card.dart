import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class DiwanCard extends StatelessWidget {
  const DiwanCard({
    required this.child,
    this.clipBehavior = Clip.antiAlias,
    this.margin = const EdgeInsets.all(4),
    super.key,
  });

  final Widget child;
  final Clip clipBehavior;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => Card(
    margin: margin,
    clipBehavior: clipBehavior,
    color: AppColors.shmaghWhite,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: AppColors.sandBeige.withValues(alpha: 0.65)),
    ),
    child: child,
  );
}
