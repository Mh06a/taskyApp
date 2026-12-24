import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/formatters/presentation_message_localizer.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/screens/profile/widgets/profile_guest_card.dart';
import 'package:tasky/presentation/screens/profile/widgets/profile_header.dart';
import 'package:tasky/presentation/screens/profile/widgets/profile_sync_row.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/confirm_dialog.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context, AuthController auth) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: AppLocalizations.of(context)!.signOutQuestion,
      message: AppLocalizations.of(context)!.signOutDescription,
      confirmLabel: AppLocalizations.of(context)!.signOut,
    );

    if (!confirmed || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    final signedOut = await auth.signOut();
    if (!context.mounted) return;

    if (!signedOut) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            PresentationMessageLocalizer.localize(
              AppLocalizations.of(context)!,
              auth.errorMessage ?? AppLocalizations.of(context)!.signOutFailed,
            ),
          ),
        ),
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
