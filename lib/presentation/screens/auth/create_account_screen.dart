import 'package:flutter/material.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/presentation/screens/auth/models/auth_outcome.dart';
import 'package:tasky/presentation/controllers/create_account_controller.dart';
import 'package:tasky/presentation/screens/auth/widgets/auth_progress_banner.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';
import 'package:tasky/presentation/widgets/labeled_text_field.dart';

class CreateAccountScreen extends StatelessWidget {
  const CreateAccountScreen({super.key});

  Future<void> _submit(
    BuildContext context,
    CreateAccountController controller,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    final outcome = await controller.submit();

    switch (outcome) {
      case AuthOutcome.success:
        navigator.popUntil((route) => route.settings.name == AppRoutes.main);
      case AuthOutcome.confirmationRequired:
        AppSnackBar.show(messenger, message: l10n.accountCreatedMessage);
        await navigator.pushReplacementNamed(AppRoutes.signIn);
      case AuthOutcome.failed:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<CreateAccountController>();
    final error = controller.errorMessage;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.createAccount)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          FormHeading(
            title: AppLocalizations.of(context)!.makeItYours,
            subtitle: AppLocalizations.of(context)!.guestTasksKeepDescription,
          ),
          SizedBox(height: AppSizes.s24),
          if (controller.isSubmitting)
            AuthProgressBanner(
              message: AppLocalizations.of(context)!.creatingAccount,
            )
          else
            InfoBanner(
              message: AppLocalizations.of(context)!.guestTasksKept,
              icon: Icons.cloud_outlined,
            ),
          SizedBox(height: AppSizes.s16),
          if (error != null) ...[
            InfoBanner(
              message: error.text(AppLocalizations.of(context)!),
              tone: InfoBannerTone.error,
            ),
            SizedBox(height: AppSizes.s16),
          ],
          LabeledTextField(
            label: AppLocalizations.of(context)!.displayName,
            controller: controller.nameController,
            maxLength: Limits.userName,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            enabled: !controller.isSubmitting,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.nameError,
            ),
          ),
          SizedBox(height: AppSizes.s16),
          LabeledTextField(
            label: AppLocalizations.of(context)!.emailAddress,
            controller: controller.emailController,
            hintText: AppLocalizations.of(context)!.emailPlaceholder,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            enabled: !controller.isSubmitting,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.emailError,
            ),
          ),
          SizedBox(height: AppSizes.s16),
          LabeledTextField(
            label: AppLocalizations.of(context)!.password,
            controller: controller.passwordController,
            helperText: AppLocalizations.of(
              context,
            )!.atLeastCharacters(Limits.passwordMin),
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            enabled: !controller.isSubmitting,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.passwordError,
            ),
            onSubmitted: (_) => _submit(context, controller),
          ),
          SizedBox(height: AppSizes.s16),
          Center(
            child: TextButton(
              onPressed: controller.isSubmitting
                  ? null
                  : () => Navigator.of(
                      context,
                    ).pushReplacementNamed(AppRoutes.signIn),
              child: Text(AppLocalizations.of(context)!.alreadyHaveAccount),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          AppButton(
            text: AppLocalizations.of(context)!.createAccount,
            isLoading: controller.isSubmitting,
            onPressed: () => _submit(context, controller),
          ),
        ],
      ),
    );
  }
}
