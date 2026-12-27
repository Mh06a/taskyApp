import 'package:flutter/material.dart';
import 'package:tasky/presentation/screens/sync/models/sync_phase.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

class ProfileSyncRow extends StatelessWidget {
  const ProfileSyncRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<SyncController, (bool, SyncPhase)>(
      selector: (_, controller) => (controller.isEnabled, controller.phase),
      builder: (context, state, _) => NavRow(
        leading: const Icon(Icons.cloud_outlined),
        title: AppLocalizations.of(context)!.cloudSync,
        subtitle: _statusText(AppLocalizations.of(context)!, state),
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.cloudSync),
      ),
    );
  }

  String _statusText(AppLocalizations l10n, (bool, SyncPhase) state) {
    final (isEnabled, phase) = state;
    if (!isEnabled) return l10n.off;

    return switch (phase) {
      SyncPhase.idle => l10n.readyToSync,
      SyncPhase.syncing => l10n.syncing,
      SyncPhase.upToDate => l10n.upToDate,
      SyncPhase.offline => l10n.offline,
      SyncPhase.failed => l10n.needsAttention,
    };
  }
}
