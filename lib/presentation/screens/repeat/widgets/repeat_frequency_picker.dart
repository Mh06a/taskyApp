import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/repeat/models/repeat_choice.dart';
import 'package:tasky/presentation/widgets/radio_option_tile.dart';

/// The four frequency choices laid out as a two-by-two grid.
class RepeatFrequencyPicker extends StatelessWidget {
  const RepeatFrequencyPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final RepeatChoice selected;
  final ValueChanged<RepeatChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    const choices = RepeatChoice.values;

    return Column(
      children: [
        for (var row = 0; row < choices.length; row += 2)
          Row(
            children: [
              for (var i = row; i < row + 2; i++) ...[
                if (i > row) SizedBox(width: AppSizes.s8),
                Expanded(
                  child: RadioOptionTile(
                    title: switch (choices[i]) {
                      RepeatChoice.daily => AppLocalizations.of(context)!.daily,
                      RepeatChoice.weekly => AppLocalizations.of(
                        context,
                      )!.weekly,
                      RepeatChoice.monthly => AppLocalizations.of(
                        context,
                      )!.monthly,
                      RepeatChoice.custom => AppLocalizations.of(
                        context,
                      )!.custom,
                    },
                    selected: choices[i] == selected,
                    onTap: () => onSelected(choices[i]),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
