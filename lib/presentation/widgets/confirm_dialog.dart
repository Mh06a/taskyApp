import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/app_destructive_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';

/// Confirmation dialog with a destructive primary action and a cancel.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  /// Resolves to true only when the user confirmed.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        confirmLabel: confirmLabel,
      ),
    );

    return confirmed == true;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          SizedBox(height: AppSizes.s20),
          AppDestructiveButton(
            text: confirmLabel,
            onPressed: () => Navigator.pop(context, true),
          ),
          SizedBox(height: AppSizes.s8),
          AppOutlinedButton(
            text: AppLocalizations.of(context)!.cancel,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
  }
}
