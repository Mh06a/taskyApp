import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/presentation/widgets/labeled_text_field.dart';

class WelcomeNameInput extends StatelessWidget {
  const WelcomeNameInput({
    super.key,
    required this.controller,
    required this.enabled,
    this.errorText,
  });

  final TextEditingController controller;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabeledTextField(
          label: AppLocalizations.of(context)!.yourName,
          controller: controller,
          maxLength: Limits.userName,
          textCapitalization: TextCapitalization.words,
          enabled: enabled,
          hintText: AppLocalizations.of(context)!.eSara,
          errorText: errorText,
        ),
        SizedBox(height: AppSizes.s8),
        Text(
          AppLocalizations.of(context)!.profileNameLater,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
