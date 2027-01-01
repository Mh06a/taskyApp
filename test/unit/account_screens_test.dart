import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/controllers/auth_controller.dart';
import 'package:tasky/presentation/controllers/reset_password_controller.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/presentation/screens/auth/reset_password_screen.dart';
import 'package:tasky/presentation/screens/profile/widgets/sign_out_dialog.dart';

class _FakeAuthController extends Fake implements AuthController {
  bool codeIsRight = false;
  String? resetEmail;

  @override
  UiMessage? get errorMessage => UiMessage.invalidCode;

  @override
  Future<bool> requestPasswordReset(String email) async => true;

  @override
  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    resetEmail = email;
    return codeIsRight;
  }
}

void main() {
  Future<AppLocalizations> pump(WidgetTester tester, Widget Function() open) {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester
        .pumpWidget(
          ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              locale: const Locale('ar'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute<void>(builder: (_) => open())),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        )
        .then((_) => AppLocalizations.delegate.load(const Locale('ar')));
  }

  testWidgets('password reset asks for a code, then the new password', (
    tester,
  ) async {
    final auth = _FakeAuthController();
    final l10n = await pump(
      tester,
      () => ChangeNotifierProvider(
        create: (_) => ResetPasswordController(
          authController: auth,
          initialEmail: 'a@example.com',
        ),
        child: const ResetPasswordScreen(),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.sendCode));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '123456');
    // The last field is below the fold on a screen this small.
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'new-password');
    await tester.tap(find.text(l10n.changePassword));
    await tester.pumpAndSettle();
    expect(find.text(l10n.resetCodeInvalid), findsOneWidget);

    auth.codeIsRight = true;
    await tester.tap(find.text(l10n.changePassword));
    await tester.pumpAndSettle();
    expect(auth.resetEmail, 'a@example.com');
    expect(find.byType(ResetPasswordScreen), findsNothing);
    expect(find.text(l10n.passwordChanged), findsOneWidget);
  });

  testWidgets('sign-out dialog returns the chosen option', (tester) async {
    SignOutChoice? choice;
    final l10n = await pump(
      tester,
      () => Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async => choice = await SignOutDialog.show(context),
            child: const Text('sign out'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('sign out'));
    await tester.pumpAndSettle();

    final remove = find.text(l10n.signOutRemoveData);
    await tester.ensureVisible(remove);
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(choice, SignOutChoice.removeData);
  });
}
