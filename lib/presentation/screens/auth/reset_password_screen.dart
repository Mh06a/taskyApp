import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/controllers/reset_password_controller.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';
import 'package:tasky/presentation/widgets/labeled_text_field.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  Future<void> _submit(
    BuildContext context,
    ResetPasswordController controller,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context)!.passwordChanged;

    if (!await controller.submit()) return;

    AppSnackBar.show(
      messenger,
      message: message,
      type: AppSnackBarType.success,
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ResetPasswordController>();
    final l10n = AppLocalizations.of(context)!;
    final error = controller.errorMessage;
    final busy = controller.isSubmitting;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.resetPassword)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          FormHeading(
            title: l10n.resetPassword,
            subtitle: controller.codeSent
                ? l10n.resetCodeSent
                : l10n.resetPasswordIntro,
          ),
          SizedBox(height: AppSizes.s24),
          if (error != null) ...[
            InfoBanner(message: error.text(l10n), tone: InfoBannerTone.error),
            SizedBox(height: AppSizes.s16),
          ],
          LabeledTextField(
            label: l10n.emailAddress,
            controller: controller.emailController,
            hintText: l10n.emailPlaceholder,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            enabled: !busy && !controller.codeSent,
            errorText: fieldErrorText(l10n, controller.emailError),
          ),
          if (controller.codeSent) ...[
            SizedBox(height: AppSizes.s16),
            LabeledTextField(
              label: l10n.resetCode,
              controller: controller.codeController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.oneTimeCode],
              enabled: !busy,
              errorText: fieldErrorText(l10n, controller.codeError),
            ),
            SizedBox(height: AppSizes.s16),
            LabeledTextField(
              label: l10n.newPassword,
              controller: controller.passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              enabled: !busy,
              errorText: fieldErrorText(l10n, controller.passwordError),
              onSubmitted: (_) => _submit(context, controller),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: controller.codeSent
            ? [
                AppButton(
                  text: l10n.changePassword,
                  onPressed: busy ? null : () => _submit(context, controller),
                ),
                AppOutlinedButton(
                  text: l10n.resendCode,
                  onPressed: busy ? null : controller.sendCode,
                ),
              ]
            : [
                AppButton(
                  text: l10n.sendCode,
                  onPressed: busy ? null : controller.sendCode,
                ),
              ],
      ),
    );
  }
}
