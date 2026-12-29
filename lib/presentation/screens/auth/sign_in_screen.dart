import 'package:flutter/material.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/app/guest_tasks_arguments.dart';
import 'package:tasky/presentation/controllers/sign_in_controller.dart';
import 'package:tasky/presentation/screens/auth/models/sign_in_step.dart';
import 'package:tasky/presentation/screens/auth/widgets/auth_progress_banner.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';
import 'package:tasky/presentation/widgets/labeled_text_field.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  Future<void> _submit(
    BuildContext context,
    SignInController controller,
  ) async {
    final navigator = Navigator.of(context);

    final step = await controller.submit();

    switch (step) {
      case SignInStep.signedIn:
        navigator.popUntil((route) => route.settings.name == AppRoutes.main);
      case SignInStep.chooseGuestData:
        await navigator.pushNamed(
          AppRoutes.guestTasks,
          arguments: GuestTasksArguments(
            email: controller.email,
            password: controller.password,
          ),
        );
      case SignInStep.invalid || SignInStep.failed:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SignInController>();
    final error = controller.errorMessage;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.signIn)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          FormHeading(
            title: AppLocalizations.of(context)!.welcomeBack,
            subtitle: AppLocalizations.of(context)!.signInAccountIntro,
          ),
          SizedBox(height: AppSizes.s24),
          if (controller.isSubmitting) ...[
            AuthProgressBanner(
              message: AppLocalizations.of(context)!.signingIn,
            ),
            SizedBox(height: AppSizes.s16),
          ],
          if (error != null) ...[
            InfoBanner(
              message: error.text(AppLocalizations.of(context)!),
              tone: InfoBannerTone.error,
            ),
            SizedBox(height: AppSizes.s16),
          ],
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
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            enabled: !controller.isSubmitting,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.passwordError,
            ),
            onSubmitted: (_) => _submit(context, controller),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: controller.isSubmitting
                  ? null
                  : () => Navigator.of(context).pushNamed(
                      AppRoutes.resetPassword,
                      arguments: controller.email,
                    ),
              child: Text(AppLocalizations.of(context)!.forgotPassword),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          AppButton(
            text: controller.isSubmitting
                ? AppLocalizations.of(context)!.signingIn
                : AppLocalizations.of(context)!.signIn,
            onPressed: controller.isSubmitting
                ? null
                : () => _submit(context, controller),
          ),
          AppOutlinedButton(
            text: AppLocalizations.of(context)!.createAccountAction,
            onPressed: controller.isSubmitting
                ? null
                : () => Navigator.of(
                    context,
                  ).pushReplacementNamed(AppRoutes.createAccount),
          ),
        ],
      ),
    );
  }
}
