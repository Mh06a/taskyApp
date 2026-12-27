import 'package:flutter/material.dart';
import 'package:tasky/core/extensions/context_extensions.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/theme/app_colors.dart';
import 'package:tasky/core/theme/tasky_theme_extension.dart';
import 'package:tasky/presentation/screens/sync/models/sync_phase.dart';
import 'package:tasky/presentation/formatters/task_date_formatter.dart';

/// Card describing the current state of cloud sync.
class SyncStatusCard extends StatelessWidget {
  const SyncStatusCard({
    super.key,
    required this.isEnabled,
    required this.phase,
    required this.now,
    this.lastSyncedAt,
  });

  final bool isEnabled;
  final SyncPhase phase;
  final DateTime now;
  final DateTime? lastSyncedAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final warning =
        theme.extension<TaskyThemeExtension>()?.importantForeground ??
        colorScheme.error;
    final syncedAt = lastSyncedAt;

    final (label, title, message, accent) = !isEnabled
        ? (
            AppLocalizations.of(context)!.off,
            AppLocalizations.of(context)!.syncOffTitle,
            AppLocalizations.of(context)!.syncOffDescription,
            colorScheme.onSurfaceVariant,
          )
        : switch (phase) {
            SyncPhase.idle => (
              AppLocalizations.of(context)!.ready,
              AppLocalizations.of(context)!.readyToSync,
              AppLocalizations.of(context)!.syncReadyDescription,
              colorScheme.primary,
            ),
            SyncPhase.syncing => (
              AppLocalizations.of(context)!.syncingLabel,
              AppLocalizations.of(context)!.syncingTitle,
              AppLocalizations.of(context)!.syncingDescription,
              colorScheme.primary,
            ),
            SyncPhase.upToDate => (
              AppLocalizations.of(context)!.upToDate,
              AppLocalizations.of(context)!.syncedTitle,
              syncedAt == null
                  ? AppLocalizations.of(context)!.syncedDescription
                  : AppLocalizations.of(context)!.lastSynced(
                      TaskDateFormatter.formatDueDate(
                        syncedAt,
                        locale: locale,
                        now: now,
                        l10n: AppLocalizations.of(context)!,
                      ),
                      TaskDateFormatter.formatDueTime(syncedAt, locale: locale),
                    ),
              colorScheme.primary,
            ),
            SyncPhase.offline => (
              AppLocalizations.of(context)!.offline,
              AppLocalizations.of(context)!.offlineTitle,
              AppLocalizations.of(context)!.offlineDescription,
              warning,
            ),
            SyncPhase.failed => (
              AppLocalizations.of(context)!.needsAttention,
              AppLocalizations.of(context)!.syncDidNotFinish,
              AppLocalizations.of(context)!.syncFailedDescription,
              colorScheme.error,
            ),
          };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: AppColors.alphaSubtle),
        borderRadius: BorderRadius.circular(AppSizes.r16),
        border: Border.all(
          color: accent.withValues(alpha: AppColors.alphaBorder),
          width: AppSizes.stroke1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: accent,
              letterSpacing: context.tracking(1),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.s8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: AppSizes.s4),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: AppSizes.lineHeightNormal,
            ),
          ),
          if (isEnabled && phase == SyncPhase.syncing) ...[
            SizedBox(height: AppSizes.s12),
            const LinearProgressIndicator(),
          ],
        ],
      ),
    );
  }
}
