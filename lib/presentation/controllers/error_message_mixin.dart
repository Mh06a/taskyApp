import 'package:flutter/foundation.dart';

mixin ErrorMessageMixin on ChangeNotifier {
  String? _errorMessage;
  bool _errorMessagesDisposed = false;

  String? get errorMessage => _errorMessage;

  set errorMessage(String? value) {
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
