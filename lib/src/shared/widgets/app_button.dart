import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:dailycash/src/core/utils/haptics.dart';
import 'package:material_ui/material_ui.dart';

enum AppButtonVariant { primary, outlined, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.size = AppButtonSize.large,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final AppButtonSize size;
  final bool expand;

  VoidCallback? _withHaptics(VoidCallback? cb) {
    if (cb == null) return null;
    return () {
      if (variant == AppButtonVariant.danger) {
        Haptics.medium();
      } else {
        Haptics.light();
      }
      cb();
    };
  }

  @override
  Widget build(BuildContext context) {
    final height = size == AppButtonSize.large ? 52.0 : 44.0;
    final textStyle = size == AppButtonSize.large
        ? AppTextStyles.buttonLg
        : AppTextStyles.buttonMd;
    final effectiveOnPressed = isLoading ? null : _withHaptics(onPressed);

    return SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: switch (variant) {
        AppButtonVariant.primary => _PrimaryButton(
            label: label,
            onPressed: effectiveOnPressed,
            isLoading: isLoading,
            icon: icon,
            trailingIcon: trailingIcon,
            textStyle: textStyle,
          ),
        AppButtonVariant.outlined => _OutlinedButton(
            label: label,
            onPressed: effectiveOnPressed,
            isLoading: isLoading,
            icon: icon,
            textStyle: textStyle,
          ),
        AppButtonVariant.ghost => _GhostButton(
            label: label,
            onPressed: effectiveOnPressed,
            isLoading: isLoading,
            icon: icon,
            textStyle: textStyle,
          ),
        AppButtonVariant.danger => _DangerButton(
            label: label,
            onPressed: effectiveOnPressed,
            isLoading: isLoading,
            textStyle: textStyle,
          ),
      },
    );
  }
}

enum AppButtonSize { large, medium }

// ── Variants ──────────────────────────────────────────────────────────────────

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    required this.textStyle,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final TextStyle textStyle;
  final IconData? icon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        icon: icon,
        trailingIcon: trailingIcon,
        textStyle: textStyle.copyWith(color: AppColors.textOnPrimary),
        loadingColor: AppColors.textOnPrimary,
      ),
    );
  }
}

class _OutlinedButton extends StatelessWidget {
  const _OutlinedButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    required this.textStyle,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final TextStyle textStyle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        icon: icon,
        textStyle: textStyle.copyWith(color: AppColors.primary),
        loadingColor: AppColors.primary,
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  const _GhostButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    required this.textStyle,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final TextStyle textStyle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        icon: icon,
        textStyle: textStyle.copyWith(color: AppColors.primary),
        loadingColor: AppColors.primary,
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  const _DangerButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
    required this.textStyle,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
      ),
      child: _ButtonContent(
        label: label,
        isLoading: isLoading,
        textStyle: textStyle.copyWith(color: Colors.white),
        loadingColor: Colors.white,
      ),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.isLoading,
    required this.textStyle,
    required this.loadingColor,
    this.icon,
    this.trailingIcon,
  });

  final String label;
  final bool isLoading;
  final TextStyle textStyle;
  final Color loadingColor;
  final IconData? icon;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(loadingColor),
        ),
      );
    }

    final children = <Widget>[
      if (icon != null) ...[
        Icon(icon, size: 18),
        const SizedBox(width: 8),
      ],
      Text(label, style: textStyle),
      if (trailingIcon != null) ...[
        const SizedBox(width: 8),
        Icon(trailingIcon, size: 18),
      ],
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }
}
