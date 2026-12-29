import 'package:flutter/material.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/notifications_controller.dart';
import 'package:tasky/presentation/screens/notifications/models/notifications_state.dart';
import 'package:tasky/presentation/screens/notifications/widgets/notifications_how_it_works.dart';
import 'package:tasky/presentation/screens/notifications/widgets/notifications_permission_header.dart';
import 'package:tasky/presentation/screens/notifications/widgets/notifications_status_card.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The user may change the permission in system settings and come back.
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          context.read<NotificationsController>().refreshPermissionStatus(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<NotificationsController>();
    final state = controller.state;
    final error = controller.errorMessage;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.notifications)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          NotificationsPermissionHeader(state: state),
          SizedBox(height: AppSizes.s12),
          NotificationsStatusCard(state: state),
          SizedBox(height: AppSizes.s24),
          const NotificationsHowItWorks(),
          if (state == NotificationsState.disabled) ...[
            SizedBox(height: AppSizes.s16),
            InfoBanner(
              message: AppLocalizations.of(context)!
                  .remindersNoPermissionNotice,
              icon: Icons.warning_amber_rounded,
              tone: InfoBannerTone.warning,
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
      bottomNavigationBar: BottomActionBar(
        children: switch (state) {
          NotificationsState.allowed => [
            AppOutlinedButton(
              text: AppLocalizations.of(context)!.turnOffReminders,
              onPressed: controller.isBusy ? null : controller.turnOff,
            ),
          ],
          NotificationsState.disabled => [
            AppButton(
              text: AppLocalizations.of(context)!.allowNotifications,
              isLoading: controller.isBusy,
              onPressed: controller.allow,
            ),
          ],
          NotificationsState.notRequested => [
            AppButton(
              text: AppLocalizations.of(context)!.allowNotifications,
              isLoading: controller.isBusy,
              onPressed: controller.allow,
            ),
            AppOutlinedButton(
              text: AppLocalizations.of(context)!.notNow,
              onPressed: controller.isBusy
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
          ],
        },
      ),
    );
  }
}
