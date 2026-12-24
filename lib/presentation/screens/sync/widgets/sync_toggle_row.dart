import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';

/// sync across devices switch.
class SyncToggleRow extends StatelessWidget {
  const SyncToggleRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GroupedCard(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: AppSizes.s16),
          title: Text(AppLocalizations.of(context)!.syncAcrossDevices),
          subtitle: Text(AppLocalizations.of(context)!.optional),
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
