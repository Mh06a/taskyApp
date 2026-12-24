import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

class ProfileSyncRow extends StatelessWidget {
  const ProfileSyncRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<SyncController, String>(
      selector: (_, controller) => controller.statusLabel,
      builder: (context, statusLabel, _) => NavRow(
        leading: const Icon(Icons.cloud_outlined),
        title: AppLocalizations.of(context)!.cloudSync,
        subtitle: statusLabel,
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.cloudSync),
      ),
    );
  }
}
