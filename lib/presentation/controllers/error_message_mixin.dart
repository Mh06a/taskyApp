import 'package:flutter/foundation.dart';
import 'package:tasky/presentation/controllers/ui_message.dart';

mixin ErrorMessageMixin on ChangeNotifier {
  UiMessage? _errorMessage;
  bool _errorMessagesDisposed = false;

  UiMessage? get errorMessage => _errorMessage;

  set errorMessage(UiMessage? value) {
    if (_errorMessagesDisposed) return;
    if (_errorMessage == value) return;
    _errorMessage = value;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessagesDisposed) return;
    if (_errorMessage == null) return;

    _errorMessage = null;
    notifyListeners();
  }

  void disposeErrorMessages() {
    _errorMessagesDisposed = true;
  }
}
