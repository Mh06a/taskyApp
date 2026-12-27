import 'package:flutter/material.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';
import 'package:tasky/core/enums/validation_error.dart';
import 'package:tasky/core/validators/validators.dart';
import 'package:tasky/presentation/controllers/error_message_mixin.dart';
import 'package:tasky/presentation/controllers/profile_controller.dart';

class WelcomeController extends ChangeNotifier with ErrorMessageMixin {
  WelcomeController({required ProfileController profileController})
    : _profileController = profileController {
    nameController.addListener(_onNameChanged);
  }

  final ProfileController _profileController;
  final TextEditingController nameController = TextEditingController();

  ValidationError? _nameError;
  bool _validated = false;
  bool _isSaving = false;
  bool _disposed = false;

  ValidationError? get nameError => _nameError;
  bool get isSaving => _isSaving || _profileController.isSaving;

  void _onNameChanged() {
    if (!_disposed && _validated) {
      _validateName();
    }
  }

  void _validateName() {
    final name = nameController.text.trim();
    _nameError = Validators.userName(name);
    _notify();
  }

  Future<bool> continueSave({required String defaultQuote}) async {
    if (_disposed || isSaving) return false;
    _validated = true;
    _validateName();

    if (_nameError != null) {
      return false;
    }

    clearError();
    _isSaving = true;
    _notify();
    try {
      final success = await _profileController.save(
        name: nameController.text.trim(),
        quote: defaultQuote,
      );
      if (_disposed) return success;
      if (!success) {
        errorMessage =
            _profileController.errorMessage ?? UiMessage.couldNotSaveProfile;
      }
      return success;
    } catch (error) {
      if (!_disposed) {
        debugPrint('Welcome profile save failed: $error');
        errorMessage = UiMessage.couldNotSaveProfile;
      }
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    disposeErrorMessages();
    nameController.removeListener(_onNameChanged);
    nameController.dispose();
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
