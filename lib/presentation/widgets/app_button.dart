import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/button_label.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (isLoading) {
      child = SizedBox(
        width: AppSizes.icon20,
        height: AppSizes.icon20,
        child: CircularProgressIndicator(
          strokeWidth: AppSizes.stroke2,
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      );
    } else if (icon case final iconData?) {
      child = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(iconData, size: AppSizes.icon20),
          SizedBox(width: AppSizes.s8),
          Flexible(child: ButtonLabel(text)),
        ],
      );
    } else {
      child = ButtonLabel(text);
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: double.infinity,
        minHeight: AppSizes.buttonHeight,
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
    );
  }
}
