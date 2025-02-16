import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:flutter/material.dart';

class ValidationManager {
  // Validates display name
  static String? displayNameValidator(
    BuildContext context,
    String? displayName,
  ) {
    final localization = context.localization;

    // Trim the displayName to remove leading/trailing spaces
    displayName = displayName?.trim();

    // Check if the displayName is null, empty, or contains only whitespace
    if (displayName == null || displayName.isEmpty) {
      return localization.full_name_empty;
    }

    // Check if the displayName contains only numbers
    if (_containsOnlyNumbers(displayName)) {
      return localization.full_name_cannot_be_only_numbers;
    }

    // Check if the displayName contains only letters, numbers, and spaces
    if (!_containsValidCharacters(displayName)) {
      return localization.full_name_no_special_characters;
    }

    // Check if the displayName is at least 3 characters long
    if (displayName.length < 3) {
      return localization.full_name_minimum_length;
    }

    // Check if the displayName is no longer than 20 characters
    if (displayName.length > 20) {
      return localization.full_name_maximum_length;
    }

    // If all checks pass, return null (no error)
    return null;
  }

  // Validates Egyptian phone numbers
  static String? phoneValidator(BuildContext context, String? phone) {
    final localization = context.localization;

    // Trim the phone number to remove leading/trailing spaces
    phone = phone?.trim();

    // Check if the phone number is null, empty, or contains only whitespace
    if (phone == null || phone.isEmpty) {
      return localization.phone_empty;
    }

    // Check if the phone number matches the Egyptian phone number format
    if (!_isValidEgyptianPhoneNumber(phone)) {
      return localization.phone_invalid_format;
    }

    // If all checks pass, return null (no error)
    return null;
  }

  // Helper method to check if a string contains only numbers
  static bool _containsOnlyNumbers(String input) {
    final RegExp onlyNumbersRegex = RegExp(r'^[0-9]+$');
    return onlyNumbersRegex.hasMatch(input);
  }

  // Helper method to check if a string contains
  // only letters, numbers, and spaces
  static bool _containsValidCharacters(String input) {
    final RegExp validCharactersRegex = RegExp(r'^[a-zA-Z0-9 ]+$');
    return validCharactersRegex.hasMatch(input);
  }

  // Helper method to check if a phone number is a valid Egyptian mobile number
  static bool _isValidEgyptianPhoneNumber(String phone) {
    final RegExp regex = RegExp(r'^(010|011|012|015|016|017)[0-9]{8}$');
    return regex.hasMatch(phone);
  }

  static String? emailValidator(BuildContext context, String? value) {
    final localization = context.localization;

    if (value == null || value.isEmpty || value.trim().isEmpty) {
      return localization.email_empty;
    }
    if (!RegExp(
      r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$',
    ).hasMatch(value)) {
      return localization.email_valid;
    }
    return null;
  }

  static String? otpValidator(BuildContext context, String? value) {
    final localization = context.localization;
    if (value == null || value.isEmpty || value.trim().isEmpty) {
      return localization.otp_empty;
    }
    if (!RegExp(r'^(?=.*?[0-9])').hasMatch(value)) {
      return localization.otp_valid;
    }
    return null;
  }

  static String? passwordValidator(BuildContext context, String? value) {
    final localization = context.localization;

    if (value == null || value.isEmpty || value.trim().isEmpty) {
      return localization.password_empty; // "Password cannot be empty"
    }

    if (!hasMinLength(value)) {
      return localization
          .password_length; // "Password must be at least 8 characters long"
    }

    if (!hasLowerCase(value)) {
      // "Password must include at least one lowercase letter"
      return localization.password_missing_lowercase;
    }

    if (!hasUpperCase(value)) {
      // "Password must include at least one uppercase letter"
      return localization.password_missing_uppercase;
    }

    if (!hasNumber(value)) {
      // "Password must include at least one numeric digit"
      return localization.password_missing_number;
    }

    if (!hasSpecialCharacter(value)) {
      // "Password must include at least one special character"
      return localization.password_missing_special;
    }

    return null; // Password is valid
  }

  static bool isEmailValid(String email) {
    return RegExp(
      r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$',
    ).hasMatch(email);
  }

  static bool isPasswordValid(String password) {
    return RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&#])[A-Za-z\d@$!%*?&]{8,}$#',
    ).hasMatch(password);
  }

  static String? repeatPasswordValidator(
    BuildContext context, {
    String? value,
    String? password,
  }) {
    final localization = context.localization;
    if (value != password) {
      return localization.password_does_not_match;
    }
    return null;
  }

  static bool hasLowerCase(String password) {
    return RegExp(r'^(?=.*[a-z])').hasMatch(password);
  }

  static bool hasUpperCase(String password) {
    return RegExp(r'^(?=.*[A-Z])').hasMatch(password);
  }

  static bool hasNumber(String password) {
    return RegExp(r'^(?=.*?[0-9])').hasMatch(password);
  }

  static bool hasSpecialCharacter(String password) {
    return RegExp(r'^(?=.*?[#?!@$%^&*-])').hasMatch(password);
  }

  static bool hasMinLength(String password) {
    return RegExp(r'^(?=.{8,})').hasMatch(password);
  }
}
