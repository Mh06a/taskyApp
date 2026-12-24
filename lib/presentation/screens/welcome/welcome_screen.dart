import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/formatters/presentation_message_localizer.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';
import 'package:tasky/presentation/controllers/welcome_controller.dart';
import 'package:tasky/presentation/screens/welcome/widgets/welcome_header.dart';
import 'package:tasky/presentation/screens/welcome/widgets/welcome_info_box.dart';
import 'package:tasky/presentation/screens/welcome/widgets/welcome_name_input.dart';
import 'package:tasky/presentation/widgets/app_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _continue(BuildContext context) async {
    final controller = context.read<WelcomeController>();
    final success = await controller.continueSave();

    if (!context.mounted) return;

    if (!success) {
      if (controller.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              PresentationMessageLocalizer.localize(
                AppLocalizations.of(context)!,
                controller.errorMessage!,
              ),
            ),
          ),
        );
      }
      return;
    }

    Navigator.of(context).pushReplacementNamed(AppRoutes.main);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WelcomeController>();
    final profileController = context.watch<ProfileController>();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.screenHorizontalPadding,
            vertical: AppSizes.screenVerticalPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: AppSizes.s24),
              const WelcomeHeader(),
              SizedBox(height: AppSizes.s32),
              WelcomeNameInput(
                controller: controller.nameController,
                enabled: !profileController.isSaving,
                errorText: controller.nameError,
              ),
              SizedBox(height: AppSizes.s24),
              const WelcomeInfoBox(),
              const Spacer(),
              AppButton(
                text: AppLocalizations.of(context)!.startUsingTasky,
                onPressed: profileController.isSaving
                    ? null
                    : () => _continue(context),
                isLoading: profileController.isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
