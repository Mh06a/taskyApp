import 'package:flutter/material.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/privacy_controller.dart';
import 'package:tasky/presentation/widgets/app_destructive_button.dart';
import 'package:tasky/presentation/widgets/confirm_dialog.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  Future<void> _clearData(
    BuildContext context,
    PrivacyController controller,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.clearDataQuestion,
      message: controller.canDeleteAccount
          ? l10n.dataExplanationAccount
          : l10n.dataExplanation,
      confirmLabel: l10n.clearData,
    );

    if (!confirmed || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final cleared = await controller.clearDeviceData();

    if (!cleared) return;

    AppSnackBar.show(
      messenger,
      message: l10n.dataCleared,
      type: AppSnackBarType.success,
    );
    await navigator.pushNamedAndRemoveUntil(
      controller.needsWelcome ? AppRoutes.welcome : AppRoutes.main,
      (_) => false,
    );
  }

  Future<void> _deleteAccount(
    BuildContext context,
    PrivacyController controller,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.deleteAccountQuestion,
      message: l10n.deleteAccountExplanation,
      confirmLabel: l10n.deleteAccount,
    );

    if (!confirmed || !context.mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    if (!await controller.deleteAccount()) return;

    AppSnackBar.show(
      messenger,
      message: l10n.accountDeleted,
      type: AppSnackBarType.success,
    );
    await navigator.pushNamedAndRemoveUntil(
      controller.needsWelcome ? AppRoutes.welcome : AppRoutes.main,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PrivacyController>();
    final error = controller.errorMessage;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.privacyData)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          FormHeading(
            title: AppLocalizations.of(context)!.privacyYourData,
            subtitle: AppLocalizations.of(context)!.privacyIntro,
          ),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.whereDataLives),
          GroupedCard(
            children: [
              NavRow(
                leading: Icon(Icons.phone_android_rounded),
                title: AppLocalizations.of(context)!.onThisDevice,
                subtitle: AppLocalizations.of(context)!.localDataDescription,
              ),
              NavRow(
                leading: Icon(Icons.cloud_outlined),
                title: AppLocalizations.of(context)!.cloudOptional,
                subtitle: AppLocalizations.of(
                  context,
                )!.cloudOptionalDescription,
              ),
            ],
          ),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.manage),
          AppDestructiveButton(
            text: controller.isClearing
                ? AppLocalizations.of(context)!.clearing
                : AppLocalizations.of(context)!.clearDataDevice,
            onPressed: controller.isClearing
                ? null
                : () => _clearData(context, controller),
          ),
          if (controller.canDeleteAccount) ...[
            SizedBox(height: AppSizes.s16),
            AppDestructiveButton(
              text: AppLocalizations.of(context)!.deleteAccount,
              onPressed: controller.isClearing
                  ? null
                  : () => _deleteAccount(context, controller),
            ),
          ],
          if (error != null) ...[
            SizedBox(height: AppSizes.s16),
            InfoBanner(
              message: error.text(AppLocalizations.of(context)!),
              tone: InfoBannerTone.error,
            ),
          ],
        ],
      ),
    );
  }
}
