import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Button text that wraps, and lets the button grow, when the user has a
/// large system font.
class ButtonLabel extends StatelessWidget {
  const ButtonLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSizes.s8),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}
