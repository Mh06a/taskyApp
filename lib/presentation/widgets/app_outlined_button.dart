import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Secondary full-width action, e.g. cancel next to a primary [AppButton].
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton(onPressed: onPressed, child: Text(text)),
    );
  }
}
