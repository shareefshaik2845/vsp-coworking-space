import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_button.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final String? message;
  final String? confirmLabel;
  final String? cancelLabel;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final Widget? content;
  final IconData? icon;
  final Color? iconColor;

  const AppDialog({
    super.key,
    required this.title,
    this.message,
    this.confirmLabel,
    this.cancelLabel,
    this.onConfirm,
    this.onCancel,
    this.content,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 48.w, color: iconColor ?? Theme.of(context).colorScheme.primary),
            16.verticalSpace,
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            12.verticalSpace,
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
          if (content != null) ...[
            16.verticalSpace,
            content!,
          ],
          24.verticalSpace,
          Row(
            children: [
              if (cancelLabel != null) ...[
                Expanded(
                  child: AppButton(
                    label: cancelLabel!,
                    isOutlined: true,
                    onPressed: onCancel ?? () => Navigator.pop(context),
                  ),
                ),
                12.horizontalSpace,
              ],
              if (confirmLabel != null)
                Expanded(
                  child: AppButton(
                    label: confirmLabel!,
                    onPressed: onConfirm,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
