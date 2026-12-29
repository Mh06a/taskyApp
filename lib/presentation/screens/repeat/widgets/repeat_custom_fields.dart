import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/repeat/models/repeat_unit.dart';

/// "Every [N] [Days | Weeks]" inputs of a custom repeat.
class RepeatCustomFields extends StatelessWidget {
  const RepeatCustomFields({
    super.key,
    required this.intervalController,
    required this.unit,
    required this.onUnitChanged,
    this.errorText,
  });

  final TextEditingController intervalController;
  final RepeatUnit unit;
  final ValueChanged<RepeatUnit> onUnitChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: intervalController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 2,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.every,
              counterText: '',
              errorText: errorText,
              errorMaxLines: 2,
            ),
          ),
        ),
        SizedBox(width: AppSizes.s12),
        Expanded(
          child: DropdownButtonFormField<RepeatUnit>(
            initialValue: unit,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.unit,
            ),
            items: [
              for (final value in RepeatUnit.values)
                DropdownMenuItem(
                  value: value,
                  child: Text(
                    value == RepeatUnit.days
                        ? AppLocalizations.of(context)!.days
                        : AppLocalizations.of(context)!.weeks,
                  ),
                ),
            ],
            onChanged: (value) {
              if (value != null) onUnitChanged(value);
            },
          ),
        ),
      ],
    );
  }
}
