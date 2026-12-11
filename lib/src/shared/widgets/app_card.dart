import 'package:dailycash/src/core/constants/app_border_radius.dart';
import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.color,
    this.borderRadius,
    this.border,
    this.shadows,
  });

  final Widget child;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Color? color;
  final BorderRadius? borderRadius;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? AppRadius.radiusLg;

    final container = Container(
      decoration: BoxDecoration(
        color: color ?? (isDark ? AppColors.darkCard : AppColors.cardBackground),
        borderRadius: radius,
        border: border ??
            Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.border,
              width: 1,
            ),
        boxShadow: shadows ?? AppColors.cardShadow,
      ),
      child: padding != null
          ? Padding(padding: padding!, child: child)
          : child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: container,
      );
    }
    return container;
  }
}
