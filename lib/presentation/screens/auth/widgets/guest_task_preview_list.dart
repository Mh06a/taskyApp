import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/domain/entities/task_instance.dart';
import 'package:tasky/presentation/formatters/task_meta_formatter.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

/// The first few guest tasks, with a "+ N more" line for the rest.
class GuestTaskPreviewList extends StatelessWidget {
  const GuestTaskPreviewList({
    super.key,
    required this.instances,
    required this.hiddenCount,
    required this.now,
  });

  final List<TaskInstance> instances;
  final int hiddenCount;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GroupedCard(
          children: [
            for (final instance in instances)
              NavRow(
                leading: const Icon(Icons.radio_button_unchecked_rounded),
                title: instance.task.title,
                subtitle: TaskMetaFormatter.format(
                  instance,
                  locale: locale,
                  now: now,
                  l10n: AppLocalizations.of(context)!,
                ),
              ),
          ],
        ),
        if (hiddenCount > 0) ...[
          SizedBox(height: AppSizes.s8),
          Text(
            '+ $hiddenCount more',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
