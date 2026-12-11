import 'package:dailycash/src/core/constants/app_colors.dart';
import 'package:dailycash/src/core/constants/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

enum SnackbarType { success, error, warning, info }

abstract final class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    SnackbarType type = SnackbarType.info,
    Duration duration = const Duration(seconds: 3),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(_iconFor(type), color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.bodyMd.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: _colorFor(type),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: duration,
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onAction ?? () {},
              )
            : null,
      ),
    );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, type: SnackbarType.success);

  static void error(BuildContext context, String message) =>
      show(context, message: message, type: SnackbarType.error);

  static void warning(BuildContext context, String message) =>
      show(context, message: message, type: SnackbarType.warning);

  static void info(BuildContext context, String message) =>
      show(context, message: message, type: SnackbarType.info);

  static Color _colorFor(SnackbarType type) => switch (type) {
        SnackbarType.success => AppColors.success,
        SnackbarType.error => AppColors.error,
        SnackbarType.warning => AppColors.warning,
        SnackbarType.info => AppColors.info,
      };

  static IconData _iconFor(SnackbarType type) => switch (type) {
        SnackbarType.success => Icons.check_circle_outline_rounded,
        SnackbarType.error => Icons.error_outline_rounded,
        SnackbarType.warning => Icons.warning_amber_rounded,
        SnackbarType.info => Icons.info_outline_rounded,
      };
}
