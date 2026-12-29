import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/screens/sync/models/sync_phase.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/sync/widgets/sync_account_row.dart';
import 'package:tasky/presentation/screens/sync/widgets/sync_status_card.dart';
import 'package:tasky/presentation/screens/sync/widgets/sync_toggle_row.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

class CloudSyncScreen extends StatelessWidget {
  const CloudSyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncController>();
    final auth = context.watch<AuthController>();
    final profile = context.watch<ProfileController>();
    final now = context.read<TasksController>().currentTime;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.cloudSync)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          SectionLabel(AppLocalizations.of(context)!.account),
          SyncAccountRow(
            name: profile.displayName.isEmpty
                ? AppLocalizations.of(context)!.yourName
                : profile.displayName,
            email: auth.email,
          ),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.syncPreference),
          SyncToggleRow(
            value: sync.isEnabled,
            onChanged: sync.isSyncing ? null : sync.setEnabled,
          ),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.status),
          SyncStatusCard(
            isEnabled: sync.isEnabled,
            phase: sync.phase,
            now: now,
            lastSyncedAt: sync.lastSyncedAt,
          ),
          if (sync.isEnabled && !sync.isSyncing) ...[
            SizedBox(height: AppSizes.s16),
            sync.phase == SyncPhase.failed || sync.phase == SyncPhase.offline
                ? AppButton(
                    text: AppLocalizations.of(context)!.tryAgain,
                    onPressed: sync.syncNow,
                  )
                : AppOutlinedButton(
                    text: AppLocalizations.of(context)!.syncNow,
                    onPressed: sync.syncNow,
                  ),
          ],
        ],
      ),
    );
  }
}
