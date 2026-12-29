import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';

class TaskToggleAction extends StatelessWidget {
  const TaskToggleAction({
    super.key,
    required this.isDone,
    required this.onChanged,
  });

  final bool isDone;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isDone
          ? AppLocalizations.of(context)!.markNotDone
          : AppLocalizations.of(context)!.markDone,
      child: Checkbox(
        value: isDone,
        onChanged: onChanged,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
