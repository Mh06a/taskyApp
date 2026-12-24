import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

/// One row of the task form's schedule card (due date, time or repeat).
///
/// Shows [placeholder] while there is no [value], a clear button once a value
/// is set, and is inert when [onTap] is null.
class ScheduleRow extends StatelessWidget {
  const ScheduleRow({
    super.key,
    required this.icon,
    required this.title,
    required this.placeholder,
    required this.onTap,
    required this.onClear,
    this.value,
  });

  final Widget icon;
  final String title;
  final String placeholder;
  final String? value;
  final VoidCallback? onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final current = value;

    return Opacity(
      opacity: onTap == null ? 0.5 : 1,
      child: NavRow(
        leading: icon,
        title: title,
        subtitle: current ?? placeholder,
        onTap: onTap,
        trailing: current == null || onTap == null
            ? null
            : IconButton(
                onPressed: onClear,
                tooltip: AppLocalizations.of(context)!.removeItem(title),
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }
}
