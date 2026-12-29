import 'package:flutter/material.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/auth/models/guest_import_phase.dart';
import 'package:tasky/presentation/controllers/guest_tasks_controller.dart';
import 'package:tasky/presentation/controllers/tasks_controller.dart';
import 'package:tasky/presentation/screens/auth/widgets/auth_progress_banner.dart';
import 'package:tasky/presentation/screens/auth/widgets/guest_task_preview_list.dart';
import 'package:tasky/presentation/screens/auth/widgets/guest_tasks_heading.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';

/// Asks what to do with tasks created as a guest while signing in, then
/// completes the sign-in.
class GuestTasksScreen extends StatelessWidget {
  const GuestTasksScreen({super.key});

  void _goHome(BuildContext context) {
    Navigator.of(
      context,
    ).popUntil((route) => route.settings.name == AppRoutes.main);
  }

  Future<void> _import(
    BuildContext context,
    GuestTasksController controller,
  ) async {
    final navigator = Navigator.of(context);

    if (await controller.importTasks()) {
      navigator.popUntil((route) => route.settings.name == AppRoutes.main);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GuestTasksController>();
    final now = context.read<TasksController>().currentTime;
    final count = controller.taskCount;
    final l10n = AppLocalizations.of(context)!;
    final phase = controller.phase;
    final error = controller.errorMessage;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.guestTasks),
        automaticallyImplyLeading: phase == GuestImportPhase.choosing,
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          switch (phase) {
            GuestImportPhase.choosing => GuestTasksHeading(
              title: AppLocalizations.of(context)!.guestTasksFound,
              message: l10n.guestImportQuestion(count, controller.email),
            ),
            GuestImportPhase.importing => GuestTasksHeading(
              title: AppLocalizations.of(context)!.importingTasks,
              message: l10n.guestImportingMessage(count),
            ),
            GuestImportPhase.skipped => GuestTasksHeading(
              title: AppLocalizations.of(context)!.continuingWithoutImport,
              message: l10n.guestSkippedMessage(count),
            ),
          },
          SizedBox(height: AppSizes.s24),
          if (phase == GuestImportPhase.importing)
            AuthProgressBanner(message: AppLocalizations.of(context)!.importing)
          else if (phase == GuestImportPhase.choosing)
            GuestTaskPreviewList(
              instances: controller.preview,
              hiddenCount: controller.hiddenCount,
              now: now,
            ),
          if (error != null) ...[
            SizedBox(height: AppSizes.s16),
            InfoBanner(
              message: error.text(AppLocalizations.of(context)!),
              tone: InfoBannerTone.error,
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: switch (phase) {
          GuestImportPhase.choosing => [
            AppButton(
              text: l10n.importTasks,
              onPressed: () => _import(context, controller),
            ),
            AppOutlinedButton(
              text: l10n.continueWithoutImport,
              onPressed: controller.continueWithoutImport,
            ),
          ],
          GuestImportPhase.importing => [
            AppButton(
              text: AppLocalizations.of(context)!.importing,
              onPressed: null,
            ),
          ],
          GuestImportPhase.skipped => [
            AppButton(
              text: l10n.continueHome,
              onPressed: () => _goHome(context),
            ),
          ],
        },
      ),
    );
  }
}
