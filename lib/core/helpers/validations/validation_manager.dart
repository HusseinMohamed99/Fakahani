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

  // Validates email addresses
  static String? emailValidator(BuildContext context, String? value) {
    final localization = context.localization;

    // Trim the email to remove leading/trailing spaces
    value = value?.trim();

    // Check if the email is null, empty, or contains only whitespace
    if (value == null || value.isEmpty) {
      return localization.email_empty;
    }

    // Check if the email matches a robust regex pattern
    if (!_isValidEmail(value)) {
      return localization.email_invalid_format;
    }

    // If all checks pass, return null (no error)
    return null;
  }

  // Validates OTP codes
  static String? otpValidator(BuildContext context, String? value) {
    final localization = context.localization;

    // Trim the OTP to remove leading/trailing spaces
    value = value?.trim();

    // Check if the OTP is null, empty, or contains only whitespace
    if (value == null || value.isEmpty) {
      return localization.otp_empty;
    }

    // Check if the OTP contains only numbers
    if (!_containsOnlyNumbers(value)) {
      return localization.otp_invalid_format;
    }

    // If all checks pass, return null (no error)
    return null;
  }

  // Validates passwords
  static String? passwordValidator(BuildContext context, String? value) {
    final localization = context.localization;

    // Trim the password to remove leading/trailing spaces
    value = value?.trim();

    // Check if the password is null, empty, or contains only whitespace
    if (value == null || value.isEmpty) {
      return localization.password_empty;
    }

    // Check if the password meets all requirements
    if (!_isPasswordValid(value)) {
      if (!hasMinLength(value)) {
        return localization.password_length;
      }
      if (!hasLowerCase(value)) {
        return localization.password_missing_lowercase;
      }
      if (!hasUpperCase(value)) {
        return localization.password_missing_uppercase;
      }
      if (!hasNumber(value)) {
        return localization.password_missing_number;
      }
      if (!hasSpecialCharacter(value)) {
        return localization.password_missing_special;
      }
    }

    // If all checks pass, return null (no error)
    return null;
  }

  // Validates repeated passwords
  static String? repeatPasswordValidator(
    BuildContext context, {
    String? value,
    String? password,
  }) {
    final localization = context.localization;

    // Check if the repeated password matches the original password
    if (value != password) {
      return localization.password_does_not_match;
    }

    // If all checks pass, return null (no error)
    return null;
  }

  // Helper method to check if a string contains only numbers
  static bool _containsOnlyNumbers(String input) {
    final RegExp onlyNumbersRegex = RegExp(r'^[0-9]+$');
    return onlyNumbersRegex.hasMatch(input);
  }

  // Helper method to check if a string
  // contains only letters, numbers, and spaces
  static bool _containsValidCharacters(String input) {
    final RegExp validCharactersRegex = RegExp(r'^[a-zA-Z0-9 ]+$');
    return validCharactersRegex.hasMatch(input);
  }

  // Helper method to check if a phone number is a valid Egyptian mobile number
  static bool _isValidEgyptianPhoneNumber(String phone) {
    final RegExp regex = RegExp(r'^(010|011|012|015|016|017)[0-9]{8}$');
    return regex.hasMatch(phone);
  }

  // Helper method to check if an email is valid
  static bool _isValidEmail(String email) {
    return RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+').hasMatch(email);
  }

  // Helper method to check if a password is valid
  static bool _isPasswordValid(String password) {
    return hasMinLength(password) &&
        hasLowerCase(password) &&
        hasUpperCase(password) &&
        hasNumber(password) &&
        hasSpecialCharacter(password);
  }

  // Helper method to check if a password has a minimum length of 8 characters
  static bool hasMinLength(String password) {
    return password.length >= 8;
  }

  // Helper method to check if a password contains at least one lowercase letter
  static bool hasLowerCase(String password) {
    return RegExp(r'[a-z]').hasMatch(password);
  }

  // Helper method to check if a password contains at least one uppercase letter
  static bool hasUpperCase(String password) {
    return RegExp(r'[A-Z]').hasMatch(password);
  }

  // Helper method to check if a password contains at least one number
  static bool hasNumber(String password) {
    return RegExp(r'[0-9]').hasMatch(password);
  }

  // Helper method to check if a password
  // contains at least one special character
  static bool hasSpecialCharacter(String password) {
    return RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);
  }
}
