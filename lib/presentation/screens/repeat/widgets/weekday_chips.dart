import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tasky/core/constants/app_sizes.dart';

/// Seven day chips (Mon..Sun) for picking the weekdays of a weekly repeat.
class WeekdayChips extends StatelessWidget {
  const WeekdayChips({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  /// Selected weekdays, 1 = Monday ... 7 = Sunday.
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        for (var day = 1; day <= 7; day++) ...[
          if (day > 1) SizedBox(width: AppSizes.s4),
          Expanded(
            child: Semantics(
              button: true,
              selected: selected.contains(day),
              label: DateFormat.EEEE(locale).format(DateTime(2024, 1, day)),
              child: InkWell(
                onTap: () => onToggle(day),
                borderRadius: BorderRadius.circular(AppSizes.r12),
                child: Container(
                  height: AppSizes.inputHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected.contains(day)
                        ? colorScheme.primary
                        : colorScheme.surface,
                    borderRadius: BorderRadius.circular(AppSizes.r12),
                    border: Border.all(
                      color: selected.contains(day)
                          ? colorScheme.primary
                          : colorScheme.outline,
                      width: AppSizes.stroke1,
                    ),
                  ),
                  child: Text(
                    DateFormat.E(locale).format(DateTime(2024, 1, day)),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected.contains(day)
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
