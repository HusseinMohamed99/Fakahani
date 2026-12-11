import 'package:fakahani/core/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';

/// Legacy entry point kept for every existing caller; now renders
/// through the one branded [AppSnackbar] system. Prefer the typed
/// helpers in new code so success/error read correctly.
extension SnackBarExtension on BuildContext {
  void showSnackBar(String message) => AppSnackbar.info(this, message);

  void showSuccessSnackBar(String message) =>
      AppSnackbar.success(this, message);

  void showErrorSnackBar(String message) => AppSnackbar.error(this, message);
}
