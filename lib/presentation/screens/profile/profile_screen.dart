import 'package:flutter/material.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/sync_controller.dart';
import 'package:tasky/presentation/screens/profile/widgets/profile_guest_card.dart';
import 'package:tasky/presentation/screens/profile/widgets/profile_header.dart';
import 'package:tasky/presentation/screens/profile/widgets/profile_sync_row.dart';
import 'package:tasky/presentation/screens/profile/widgets/sign_out_dialog.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context, AuthController auth) async {
    final choice = await SignOutDialog.show(context);

    if (choice == null || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final removeData = choice == SignOutChoice.removeData;

    // A running sync would write the removed rows again.
    if (removeData && context.read<SyncController>().isSyncing) {
      AppSnackBar.show(
        messenger,
        message: AppLocalizations.of(context)!.pleaseWait,
        type: AppSnackBarType.error,
      );
      return;
    }

    final signedOut = await auth.signOut(
      everywhere: choice == SignOutChoice.everywhere,
      removeLocalData: removeData,
    );
    if (!context.mounted) return;

    if (!signedOut) {
      final l10n = AppLocalizations.of(context)!;
      AppSnackBar.show(
        messenger,
        message: auth.errorMessage?.text(l10n) ?? l10n.signOutFailed,
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = context.watch<ProfileController>();
    final auth = context.watch<AuthController>();
    final navigator = Navigator.of(context);
    final isGuest = auth.isGuest;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            AppSizes.screenHorizontalPadding,
            AppSizes.screenVerticalPadding,
            AppSizes.screenHorizontalPadding,
            AppSizes.bottomContentPadding,
          ),
          children: [
            Text(
              AppLocalizations.of(context)!.profile,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: AppSizes.s20),
            ProfileHeader(
              name: profile.displayName.isEmpty
                  ? AppLocalizations.of(context)!.yourName
                  : profile.displayName,
              subtitle: isGuest
                  ? AppLocalizations.of(context)!.guestMode
                  : auth.email ?? AppLocalizations.of(context)!.signedIn,
              avatarPath: profile.profile?.avatarPath,
            ),
            SizedBox(height: AppSizes.s24),
            SectionLabel(AppLocalizations.of(context)!.preferences),
            GroupedCard(
              children: [
                NavRow(
                  leading: const AppSvgIcon(assetPath: AppAssets.profileIcon),
                  title: AppLocalizations.of(context)!.editProfile,
                  subtitle: AppLocalizations.of(context)!.nameAndPhoto,
                  onTap: () => navigator.pushNamed(AppRoutes.editProfile),
                ),
                NavRow(
                  leading: const Icon(Icons.tune_rounded),
                  title: AppLocalizations.of(context)!.appSettings,
                  subtitle: AppLocalizations.of(
                    context,
                  )!.appearanceLanguageNotifications,
                  onTap: () => navigator.pushNamed(AppRoutes.settings),
                ),
              ],
            ),
            SizedBox(height: AppSizes.s24),
            if (isGuest)
              const ProfileGuestCard()
            else ...[
              SectionLabel(AppLocalizations.of(context)!.yourAccount),
              GroupedCard(children: [const ProfileSyncRow()]),
              SizedBox(height: AppSizes.s16),
              Center(
                child: TextButton(
                  onPressed: auth.isBusy ? null : () => _signOut(context, auth),
                  child: Text(AppLocalizations.of(context)!.signOut),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
