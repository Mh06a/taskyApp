import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/widgets/app_destructive_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';

enum SignOutChoice { keepData, removeData, everywhere }

/// Asks how to sign out. Resolves to null when the user cancelled.
class SignOutDialog extends StatelessWidget {
  const SignOutDialog({super.key});

  static Future<SignOutChoice?> show(BuildContext context) {
    return showDialog<SignOutChoice>(
      context: context,
      builder: (_) => const SignOutDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.signOutQuestion),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.signOutDataNotice),
          SizedBox(height: AppSizes.s20),
          AppOutlinedButton(
            text: l10n.signOut,
            onPressed: () => Navigator.pop(context, SignOutChoice.keepData),
          ),
          SizedBox(height: AppSizes.s8),
          AppOutlinedButton(
            text: l10n.signOutEverywhere,
            onPressed: () => Navigator.pop(context, SignOutChoice.everywhere),
          ),
          SizedBox(height: AppSizes.s8),
          AppDestructiveButton(
            text: l10n.signOutRemoveData,
            onPressed: () => Navigator.pop(context, SignOutChoice.removeData),
          ),
          SizedBox(height: AppSizes.s8),
          AppOutlinedButton(
            text: l10n.cancel,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
