import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/presentation/formatters/task_date_formatter.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

/// Optional end date of a repeat, with a clear button once a date is set.
class RepeatEndDateRow extends StatelessWidget {
  const RepeatEndDateRow({
    super.key,
    required this.endDate,
    required this.onTap,
    required this.onClear,
  });

  final DateTime? endDate;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final date = endDate;

    return NavRow(
      leading: const AppSvgIcon(assetPath: AppAssets.dateIcon),
      title: AppLocalizations.of(context)!.endDateOptional,
      subtitle: date == null
          ? AppLocalizations.of(context)!.noEndDate
          : TaskDateFormatter.formatFullDate(date, locale: locale),
      onTap: onTap,
      trailing: date == null
          ? null
          : IconButton(
              onPressed: onClear,
              tooltip: AppLocalizations.of(context)!.removeEndDate,
              icon: const Icon(Icons.close_rounded),
            ),
    );
  }
}
