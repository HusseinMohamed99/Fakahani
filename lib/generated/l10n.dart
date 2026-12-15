// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:fakahani/generated/intl/messages_all.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Fakahani`
  String get app_title {
    return Intl.message('Fakahani', name: 'app_title', desc: '', args: []);
  }

  /// `Faka`
  String get fak {
    return Intl.message('Faka', name: 'fak', desc: '', args: []);
  }

  /// `Hani`
  String get hani {
    return Intl.message('Hani', name: 'hani', desc: '', args: []);
  }

  /// `skip`
  String get skip {
    return Intl.message('skip', name: 'skip', desc: '', args: []);
  }

  /// `Welcome to`
  String get welcome_to {
    return Intl.message('Welcome to', name: 'welcome_to', desc: '', args: []);
  }

  /// `Discover a unique shopping experience with Fakahani. Explore our wide range of premium fresh fruits and get the best offers and high quality.`
  String get page_view_subTitle1 {
    return Intl.message(
      'Discover a unique shopping experience with Fakahani. Explore our wide range of premium fresh fruits and get the best offers and high quality.',
      name: 'page_view_subTitle1',
      desc: '',
      args: [],
    );
  }

  /// `We offer you the best carefully selected fruits. Check out the details, photos, and ratings to make sure you choose the perfect fruit`
  String get page_view_subTitle2 {
    return Intl.message(
      'We offer you the best carefully selected fruits. Check out the details, photos, and ratings to make sure you choose the perfect fruit',
      name: 'page_view_subTitle2',
      desc: '',
      args: [],
    );
  }

  /// `Start Now`
  String get start_now {
    return Intl.message('Start Now', name: 'start_now', desc: '', args: []);
  }

  /// `Search by product name`
  String get searchByProductName {
    return Intl.message(
      'Search by product name',
      name: 'searchByProductName',
      desc: '',
      args: [],
    );
  }

  /// `Search`
  String get search_view {
    return Intl.message('Search', name: 'search_view', desc: '', args: []);
  }

  /// `No products found.`
  String get no_products_found {
    return Intl.message(
      'No products found.',
      name: 'no_products_found',
      desc: '',
      args: [],
    );
  }

  /// `Start typing to search.`
  String get start_typing_to_search {
    return Intl.message(
      'Start typing to search.',
      name: 'start_typing_to_search',
      desc: '',
      args: [],
    );
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Forgot Password`
  String get forgot_password_instructions {
    return Intl.message(
      'No worries — enter your email and we will send you a password reset link.',
      name: 'forgot_password_instructions',
      desc: '',
      args: [],
    );
  }

  String get forgot_password_sent {
    return Intl.message(
      'If this email is registered, a reset link is on its way. Check your inbox and spam folder.',
      name: 'forgot_password_sent',
      desc: '',
      args: [],
    );
  }

  String get forgot_password {
    return Intl.message(
      'Forgot Password',
      name: 'forgot_password',
      desc: '',
      args: [],
    );
  }

  /// `Don't have an account?`
  String get do_not_have_account {
    return Intl.message(
      'Don\'t have an account?',
      name: 'do_not_have_account',
      desc: '',
      args: [],
    );
  }

  /// `Create an Account`
  String get create_account {
    return Intl.message(
      'Create an Account',
      name: 'create_account',
      desc: '',
      args: [],
    );
  }

  /// `Or`
  String get or {
    return Intl.message('Or', name: 'or', desc: '', args: []);
  }

  /// `Continue with Facebook`
  String get continue_with_facebook {
    return Intl.message(
      'Continue with Facebook',
      name: 'continue_with_facebook',
      desc: '',
      args: [],
    );
  }

  /// `Continue with Google`
  String get continue_with_google {
    return Intl.message(
      'Continue with Google',
      name: 'continue_with_google',
      desc: '',
      args: [],
    );
  }

  /// `Continue with Apple`
  String get continue_with_apple {
    return Intl.message(
      'Continue with Apple',
      name: 'continue_with_apple',
      desc: '',
      args: [],
    );
  }

  /// `New Account`
  String get new_account {
    return Intl.message('New Account', name: 'new_account', desc: '', args: []);
  }

  /// `Create New Account`
  String get create_new_account {
    return Intl.message(
      'Create New Account',
      name: 'create_new_account',
      desc: '',
      args: [],
    );
  }

  /// `Full Name`
  String get full_name {
    return Intl.message('Full Name', name: 'full_name', desc: '', args: []);
  }

  /// `Already have an account?`
  String get have_account {
    return Intl.message(
      'Already have an account?',
      name: 'have_account',
      desc: '',
      args: [],
    );
  }

  /// `By creating an account, you agree to:`
  String get you_agree_to {
    return Intl.message(
      'By creating an account, you agree to:',
      name: 'you_agree_to',
      desc: '',
      args: [],
    );
  }

  /// `Terms of Service`
  String get terms_of_service {
    return Intl.message(
      'Terms of Service',
      name: 'terms_of_service',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacy_policy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacy_policy',
      desc: '',
      args: [],
    );
  }

  /// `Phone Number`
  String get phone_number {
    return Intl.message(
      'Phone Number',
      name: 'phone_number',
      desc: '',
      args: [],
    );
  }

  /// `OTP`
  String get otp {
    return Intl.message('OTP', name: 'otp', desc: '', args: []);
  }

  /// `Sign in successfully`
  String get sign_in_successfully {
    return Intl.message(
      'Sign in successfully',
      name: 'sign_in_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Account created successfully`
  String get account_created_successfully {
    return Intl.message(
      'Account created successfully',
      name: 'account_created_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Email can't be empty`
  String get email_empty {
    return Intl.message(
      'Email can\'t be empty',
      name: 'email_empty',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid email address`
  String get email_valid {
    return Intl.message(
      'Please enter a valid email address',
      name: 'email_valid',
      desc: '',
      args: [],
    );
  }

  /// `Email already exists`
  String get email_already_exists {
    return Intl.message(
      'Email already exists',
      name: 'email_already_exists',
      desc: '',
      args: [],
    );
  }

  /// `Email must be at least 6 characters.`
  String get email_too_short {
    return Intl.message(
      'Email must be at least 6 characters.',
      name: 'email_too_short',
      desc: '',
      args: [],
    );
  }

  /// `Email must be less than 320 characters.`
  String get email_too_long {
    return Intl.message(
      'Email must be less than 320 characters.',
      name: 'email_too_long',
      desc: '',
      args: [],
    );
  }

  /// `Email cannot contain consecutive dots.`
  String get email_no_consecutive_dots {
    return Intl.message(
      'Email cannot contain consecutive dots.',
      name: 'email_no_consecutive_dots',
      desc: '',
      args: [],
    );
  }

  /// `Email cannot start or end with special characters.`
  String get email_invalid_start_end {
    return Intl.message(
      'Email cannot start or end with special characters.',
      name: 'email_invalid_start_end',
      desc: '',
      args: [],
    );
  }

  /// `Invalid domain format.`
  String get email_invalid_domain {
    return Intl.message(
      'Invalid domain format.',
      name: 'email_invalid_domain',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid email address.`
  String get email_invalid_format {
    return Intl.message(
      'Enter a valid email address.',
      name: 'email_invalid_format',
      desc: '',
      args: [],
    );
  }

  /// `Password can't be empty`
  String get password_empty {
    return Intl.message(
      'Password can\'t be empty',
      name: 'password_empty',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 8 characters`
  String get password_length {
    return Intl.message(
      'Password must be at least 8 characters',
      name: 'password_length',
      desc: '',
      args: [],
    );
  }

  /// `Passwords don't match`
  String get password_does_not_match {
    return Intl.message(
      'Passwords don\'t match',
      name: 'password_does_not_match',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one uppercase letter`
  String get password_missing_uppercase {
    return Intl.message(
      'Password must contain at least one uppercase letter',
      name: 'password_missing_uppercase',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one lowercase letter`
  String get password_missing_lowercase {
    return Intl.message(
      'Password must contain at least one lowercase letter',
      name: 'password_missing_lowercase',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one number`
  String get password_missing_number {
    return Intl.message(
      'Password must contain at least one number',
      name: 'password_missing_number',
      desc: '',
      args: [],
    );
  }

  /// `Password must contain at least one special character`
  String get password_missing_special {
    return Intl.message(
      'Password must contain at least one special character',
      name: 'password_missing_special',
      desc: '',
      args: [],
    );
  }

  /// `Full name can't be empty`
  String get full_name_empty {
    return Intl.message(
      'Full name can\'t be empty',
      name: 'full_name_empty',
      desc: '',
      args: [],
    );
  }

  /// `Full name must be at least 3 characters`
  String get full_name_minimum_length {
    return Intl.message(
      'Full name must be at least 3 characters',
      name: 'full_name_minimum_length',
      desc: '',
      args: [],
    );
  }

  /// `Full name must be at most 20 characters`
  String get full_name_maximum_length {
    return Intl.message(
      'Full name must be at most 20 characters',
      name: 'full_name_maximum_length',
      desc: '',
      args: [],
    );
  }

  /// `Name can only contain letters`
  String get full_name_no_special_characters {
    return Intl.message(
      'Name can only contain letters',
      name: 'full_name_no_special_characters',
      desc: '',
      args: [],
    );
  }

  /// `Name cannot be only numbers`
  String get full_name_cannot_be_only_numbers {
    return Intl.message(
      'Name cannot be only numbers',
      name: 'full_name_cannot_be_only_numbers',
      desc: '',
      args: [],
    );
  }

  /// `Phone number can't be empty`
  String get phone_empty {
    return Intl.message(
      'Phone number can\'t be empty',
      name: 'phone_empty',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid phone number`
  String get phone_valid {
    return Intl.message(
      'Please enter a valid phone number',
      name: 'phone_valid',
      desc: '',
      args: [],
    );
  }

  /// `Phone number already exists`
  String get phone_already_exists {
    return Intl.message(
      'Phone number already exists',
      name: 'phone_already_exists',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid Egyptian mobile number: 11 digits starting with 010, 011, 012 or 015.`
  String get phone_invalid_format {
    return Intl.message(
      'Enter a valid Egyptian mobile number: 11 digits starting with 010, 011, 012 or 015.',
      name: 'phone_invalid_format',
      desc: '',
      args: [],
    );
  }

  /// `OTP can't be empty`
  String get otp_empty {
    return Intl.message(
      'OTP can\'t be empty',
      name: 'otp_empty',
      desc: '',
      args: [],
    );
  }

  /// `Please enter a valid OTP`
  String get otp_valid {
    return Intl.message(
      'Please enter a valid OTP',
      name: 'otp_valid',
      desc: '',
      args: [],
    );
  }

  /// `OTP must be 4 digits`
  String get otp_length {
    return Intl.message(
      'OTP must be 4 digits',
      name: 'otp_length',
      desc: '',
      args: [],
    );
  }

  /// `OTP must contain only numbers.`
  String get otp_invalid_format {
    return Intl.message(
      'OTP must contain only numbers.',
      name: 'otp_invalid_format',
      desc: '',
      args: [],
    );
  }

  /// `The password provided is too weak.`
  String get weak_password_error {
    return Intl.message(
      'The password provided is too weak.',
      name: 'weak_password_error',
      desc: '',
      args: [],
    );
  }

  /// `The account already exists for that email.`
  String get email_already_inUse_error {
    return Intl.message(
      'The account already exists for that email.',
      name: 'email_already_inUse_error',
      desc: '',
      args: [],
    );
  }

  /// `An error occurred, please try again later.`
  String get general_error {
    return Intl.message(
      'An error occurred, please try again later.',
      name: 'general_error',
      desc: '',
      args: [],
    );
  }

  /// `You must agree to the terms of conditions.`
  String get terms_of_conditions_error {
    return Intl.message(
      'You must agree to the terms of conditions.',
      name: 'terms_of_conditions_error',
      desc: '',
      args: [],
    );
  }

  /// `Please check your internet connection`
  String get network_request_failed_message {
    return Intl.message(
      'Please check your internet connection',
      name: 'network_request_failed_message',
      desc: '',
      args: [],
    );
  }

  /// `The email address is badly formatted.`
  String get invalid_email_message {
    return Intl.message(
      'The email address is badly formatted.',
      name: 'invalid_email_message',
      desc: '',
      args: [],
    );
  }

  /// `Email/password accounts are not enabled. Please enable it in Firebase.`
  String get operation_not_allowed_message {
    return Intl.message(
      'Email/password accounts are not enabled. Please enable it in Firebase.',
      name: 'operation_not_allowed_message',
      desc: '',
      args: [],
    );
  }

  /// `This user account has been disabled by an administrator.`
  String get user_disabled_message {
    return Intl.message(
      'This user account has been disabled by an administrator.',
      name: 'user_disabled_message',
      desc: '',
      args: [],
    );
  }

  /// `An internal error occurred. Please try again later.`
  String get internal_error_message {
    return Intl.message(
      'An internal error occurred. Please try again later.',
      name: 'internal_error_message',
      desc: '',
      args: [],
    );
  }

  /// `Too many requests. Please try again later.`
  String get too_many_requests_message {
    return Intl.message(
      'Too many requests. Please try again later.',
      name: 'too_many_requests_message',
      desc: '',
      args: [],
    );
  }

  /// `Incorrect password. Please try again.`
  String get wrong_password_message {
    return Intl.message(
      'Incorrect password. Please try again.',
      name: 'wrong_password_message',
      desc: '',
      args: [],
    );
  }

  /// `No user found with this email.`
  String get user_not_found_message {
    return Intl.message(
      'No user found with this email.',
      name: 'user_not_found_message',
      desc: '',
      args: [],
    );
  }

  /// `Email or password is incorrect`
  String get email_or_password_incorrect {
    return Intl.message(
      'Email or password is incorrect',
      name: 'email_or_password_incorrect',
      desc: '',
      args: [],
    );
  }

  /// `An account already exists with a different credential.`
  String get account_exists_message {
    return Intl.message(
      'An account already exists with a different credential.',
      name: 'account_exists_message',
      desc: '',
      args: [],
    );
  }

  /// `The Google credential is invalid or expired.`
  String get invalid_credential_message {
    return Intl.message(
      'The Google credential is invalid or expired.',
      name: 'invalid_credential_message',
      desc: '',
      args: [],
    );
  }

  /// `Sign-in canceled by the user.`
  String get cancel_by_user_message {
    return Intl.message(
      'Sign-in canceled by the user.',
      name: 'cancel_by_user_message',
      desc: '',
      args: [],
    );
  }

  /// `Good Morning !..`
  String get good_morning {
    return Intl.message(
      'Good Morning !..',
      name: 'good_morning',
      desc: '',
      args: [],
    );
  }

  /// `Good Afternoon !..`
  String get good_afternoon {
    return Intl.message(
      'Good Afternoon !..',
      name: 'good_afternoon',
      desc: '',
      args: [],
    );
  }

  /// `Good Evening !..`
  String get good_evening {
    return Intl.message(
      'Good Evening !..',
      name: 'good_evening',
      desc: '',
      args: [],
    );
  }

  /// `Good Night !..`
  String get good_night {
    return Intl.message(
      'Good Night !..',
      name: 'good_night',
      desc: '',
      args: [],
    );
  }

  /// `Look for.......`
  String get look_for {
    return Intl.message(
      'Look for.......',
      name: 'look_for',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get home {
    return Intl.message('Home', name: 'home', desc: '', args: []);
  }

  /// `Products`
  String get products {
    return Intl.message('Products', name: 'products', desc: '', args: []);
  }

  /// `My Account`
  String get my_account {
    return Intl.message('My Account', name: 'my_account', desc: '', args: []);
  }

  /// `Best Selling`
  String get best_selling {
    return Intl.message(
      'Best Selling',
      name: 'best_selling',
      desc: '',
      args: [],
    );
  }

  /// `More`
  String get more {
    return Intl.message('More', name: 'more', desc: '', args: []);
  }

  /// `Search`
  String get search {
    return Intl.message('Search', name: 'search', desc: '', args: []);
  }

  /// `And Shopping`
  String get shopping {
    return Intl.message('And Shopping', name: 'shopping', desc: '', args: []);
  }

  /// `Cart`
  String get cart {
    return Intl.message('Cart', name: 'cart', desc: '', args: []);
  }

  /// `Cart`
  String get cart_title {
    return Intl.message('Cart', name: 'cart_title', desc: '', args: []);
  }

  /// `You have`
  String get you_have {
    return Intl.message('You have', name: 'you_have', desc: '', args: []);
  }

  /// `products in your shopping cart`
  String get products_item {
    return Intl.message(
      'products in your shopping cart',
      name: 'products_item',
      desc: '',
      args: [],
    );
  }

  /// `EGP`
  String get egp {
    return Intl.message('EGP', name: 'egp', desc: '', args: []);
  }

  /// `KiLo`
  String get kilo {
    return Intl.message('KiLo', name: 'kilo', desc: '', args: []);
  }

  /// `Product added successfully`
  String get product_added_successfully {
    return Intl.message(
      'Product added successfully',
      name: 'product_added_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Product removed successfully`
  String get product_removed_successfully {
    return Intl.message(
      'Product removed successfully',
      name: 'product_removed_successfully',
      desc: '',
      args: [],
    );
  }

  /// `Add to Cart`
  String get add_to_cart {
    return Intl.message('Add to Cart', name: 'add_to_cart', desc: '', args: []);
  }

  /// `Remove from Cart`
  String get remove_from_cart {
    return Intl.message(
      'Remove from Cart',
      name: 'remove_from_cart',
      desc: '',
      args: [],
    );
  }

  /// `Shipping`
  String get shipping {
    return Intl.message('Shipping', name: 'shipping', desc: '', args: []);
  }

  /// `Address`
  String get address {
    return Intl.message('Address', name: 'address', desc: '', args: []);
  }

  /// `Review`
  String get review {
    return Intl.message('Review', name: 'review', desc: '', args: []);
  }

  /// `Revision`
  String get revision {
    return Intl.message('Revision', name: 'revision', desc: '', args: []);
  }

  /// `Next`
  String get next {
    return Intl.message('Next', name: 'next', desc: '', args: []);
  }

  /// `City`
  String get city {
    return Intl.message('City', name: 'city', desc: '', args: []);
  }

  /// `Flour Number`
  String get floor_number {
    return Intl.message(
      'Flour Number',
      name: 'floor_number',
      desc: '',
      args: [],
    );
  }

  /// `House Number`
  String get house_number {
    return Intl.message(
      'House Number',
      name: 'house_number',
      desc: '',
      args: [],
    );
  }

  /// `Save Address`
  String get save_address {
    return Intl.message(
      'Save Address',
      name: 'save_address',
      desc: '',
      args: [],
    );
  }

  /// `Cart is empty`
  String get empty_cart {
    return Intl.message(
      'Cart is empty',
      name: 'empty_cart',
      desc: '',
      args: [],
    );
  }

  /// `Payment`
  String get payment {
    return Intl.message('Payment', name: 'payment', desc: '', args: []);
  }

  /// `Settings`
  String get settings {
    return Intl.message('Settings', name: 'settings', desc: '', args: []);
  }

  /// `General`
  String get general {
    return Intl.message('General', name: 'general', desc: '', args: []);
  }

  /// `Help`
  String get help {
    return Intl.message('Help', name: 'help', desc: '', args: []);
  }

  /// `About Us`
  String get about_us {
    return Intl.message('About Us', name: 'about_us', desc: '', args: []);
  }

  /// `Logout`
  String get logout {
    return Intl.message('Logout', name: 'logout', desc: '', args: []);
  }

  /// `Personal Profile`
  String get personal_profile {
    return Intl.message(
      'Personal Profile',
      name: 'personal_profile',
      desc: '',
      args: [],
    );
  }

  /// `My Orders`
  String get my_orders {
    return Intl.message('My Orders', name: 'my_orders', desc: '', args: []);
  }

  /// `Payments`
  String get payments {
    return Intl.message('Payments', name: 'payments', desc: '', args: []);
  }

  /// `Favorites`
  String get favorites {
    return Intl.message('Favorites', name: 'favorites', desc: '', args: []);
  }

  /// `Notifications`
  String get notifications {
    return Intl.message(
      'Notifications',
      name: 'notifications',
      desc: '',
      args: [],
    );
  }

  /// `Language`
  String get language {
    return Intl.message('Language', name: 'language', desc: '', args: []);
  }

  /// `English`
  String get english {
    return Intl.message('English', name: 'english', desc: '', args: []);
  }

  /// `Arabic`
  String get arabic {
    return Intl.message('Arabic', name: 'arabic', desc: '', args: []);
  }

  /// `Theme Mode`
  /// `Personal Account`
  String get personal_account {
    return Intl.message(
      'Personal Account',
      name: 'personal_account',
      desc: '',
      args: [],
    );
  }

  /// `Personal Information`
  String get personal_information {
    return Intl.message(
      'Personal Information',
      name: 'personal_information',
      desc: '',
      args: [],
    );
  }

  /// `Change Password`
  String get change_password {
    return Intl.message(
      'Change Password',
      name: 'change_password',
      desc: '',
      args: [],
    );
  }

  /// `Current Password`
  String get current_password {
    return Intl.message(
      'Current Password',
      name: 'current_password',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get new_password {
    return Intl.message(
      'New Password',
      name: 'new_password',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get confirm_password {
    return Intl.message(
      'Confirm Password',
      name: 'confirm_password',
      desc: '',
      args: [],
    );
  }

  /// `Save Changes`
  String get save_changes {
    return Intl.message(
      'Save Changes',
      name: 'save_changes',
      desc: '',
      args: [],
    );
  }

  /// `Light`
  /// `Dark`
  /// `System`
  /// `Delete Account`
  String get delete_account {
    return Intl.message(
      'Delete Account',
      name: 'delete_account',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to delete your account? This action is permanent and cannot be undone.`
  String get delete_account_confirmation {
    return Intl.message(
      'Are you sure you want to delete your account? This action is permanent and cannot be undone.',
      name: 'delete_account_confirmation',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete your account. Please sign in again and try again.`
  String get delete_account_failed {
    return Intl.message(
      'Could not delete your account. Please sign in again and try again.',
      name: 'delete_account_failed',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `All`
  String get all {
    return Intl.message('All', name: 'all', desc: '', args: []);
  }

  /// `All Products`
  String get all_products {
    return Intl.message(
      'All Products',
      name: 'all_products',
      desc: '',
      args: [],
    );
  }

  /// `Apply Filters`
  String get apply_filters {
    return Intl.message(
      'Apply Filters',
      name: 'apply_filters',
      desc: '',
      args: [],
    );
  }

  /// `Calories`
  String get calories {
    return Intl.message('Calories', name: 'calories', desc: '', args: []);
  }

  /// `Clear Filters`
  String get clear_filters {
    return Intl.message(
      'Clear Filters',
      name: 'clear_filters',
      desc: '',
      args: [],
    );
  }

  /// `Description`
  String get description {
    return Intl.message('Description', name: 'description', desc: '', args: []);
  }

  /// `Shelf Life`
  String get expiry {
    return Intl.message('Shelf Life', name: 'expiry', desc: '', args: []);
  }

  /// `Featured`
  String get featured {
    return Intl.message('Featured', name: 'featured', desc: '', args: []);
  }

  /// `Featured Offers`
  String get featured_offers {
    return Intl.message(
      'Featured Offers',
      name: 'featured_offers',
      desc: '',
      args: [],
    );
  }

  /// `Filters`
  String get filters {
    return Intl.message('Filters', name: 'filters', desc: '', args: []);
  }

  /// `g`
  String get grams {
    return Intl.message('g', name: 'grams', desc: '', args: []);
  }

  /// `Minimum Rating`
  String get min_rating {
    return Intl.message(
      'Minimum Rating',
      name: 'min_rating',
      desc: '',
      args: [],
    );
  }

  /// `months`
  String get months {
    return Intl.message('months', name: 'months', desc: '', args: []);
  }

  /// `No products yet`
  String get no_products_yet {
    return Intl.message(
      'No products yet',
      name: 'no_products_yet',
      desc: '',
      args: [],
    );
  }

  /// `No reviews yet. Be the first to review this product.`
  String get no_reviews_yet {
    return Intl.message(
      'No reviews yet. Be the first to review this product.',
      name: 'no_reviews_yet',
      desc: '',
      args: [],
    );
  }

  /// `Not organic`
  String get not_organic {
    return Intl.message('Not organic', name: 'not_organic', desc: '', args: []);
  }

  /// `Featured only`
  String get only_featured {
    return Intl.message(
      'Featured only',
      name: 'only_featured',
      desc: '',
      args: [],
    );
  }

  /// `Organic only`
  String get only_organic {
    return Intl.message(
      'Organic only',
      name: 'only_organic',
      desc: '',
      args: [],
    );
  }

  /// `Organic`
  String get organic {
    return Intl.message('Organic', name: 'organic', desc: '', args: []);
  }

  String get farming_type {
    return Intl.message(
      'Farming type',
      name: 'farming_type',
      desc: '',
      args: [],
    );
  }

  /// `Price Range`
  String get price_range {
    return Intl.message('Price Range', name: 'price_range', desc: '', args: []);
  }

  /// `Quantity`
  String get quantity {
    return Intl.message('Quantity', name: 'quantity', desc: '', args: []);
  }

  /// `results`
  String get results {
    return Intl.message('results', name: 'results', desc: '', args: []);
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `See all reviews`
  String get see_all_reviews {
    return Intl.message(
      'See all reviews',
      name: 'see_all_reviews',
      desc: '',
      args: [],
    );
  }

  /// `Shop Now`
  String get shop_now {
    return Intl.message('Shop Now', name: 'shop_now', desc: '', args: []);
  }

  /// `Something went wrong`
  String get something_went_wrong {
    return Intl.message(
      'Something went wrong',
      name: 'something_went_wrong',
      desc: '',
      args: [],
    );
  }

  /// `Sort By`
  String get sort_by {
    return Intl.message('Sort By', name: 'sort_by', desc: '', args: []);
  }

  /// `Name`
  String get sort_name {
    return Intl.message('Name', name: 'sort_name', desc: '', args: []);
  }

  /// `Price: Low to High`
  String get sort_price_asc {
    return Intl.message(
      'Price: Low to High',
      name: 'sort_price_asc',
      desc: '',
      args: [],
    );
  }

  /// `Price: High to Low`
  String get sort_price_desc {
    return Intl.message(
      'Price: High to Low',
      name: 'sort_price_desc',
      desc: '',
      args: [],
    );
  }

  /// `Highest Rated`
  String get sort_rating {
    return Intl.message(
      'Highest Rated',
      name: 'sort_rating',
      desc: '',
      args: [],
    );
  }

  /// `Most Relevant`
  String get sort_relevance {
    return Intl.message(
      'Most Relevant',
      name: 'sort_relevance',
      desc: '',
      args: [],
    );
  }

  /// `Top Rated`
  String get top_rated {
    return Intl.message('Top Rated', name: 'top_rated', desc: '', args: []);
  }

  /// `Total`
  String get total {
    return Intl.message('Total', name: 'total', desc: '', args: []);
  }

  /// `Try a different search or adjust the filters`
  String get try_different_search {
    return Intl.message(
      'Try a different search or adjust the filters',
      name: 'try_different_search',
      desc: '',
      args: [],
    );
  }

  /// `View All`
  String get view_all {
    return Intl.message('View All', name: 'view_all', desc: '', args: []);
  }

  /// `Weight`
  String get weight {
    return Intl.message('Weight', name: 'weight', desc: '', args: []);
  }

  /// `Write a Review`
  String get write_review {
    return Intl.message(
      'Write a Review',
      name: 'write_review',
      desc: '',
      args: [],
    );
  }

  /// `Add Address`
  String get add_address {
    return Intl.message('Add Address', name: 'add_address', desc: '', args: []);
  }

  /// `Address saved`
  String get address_saved {
    return Intl.message(
      'Address saved',
      name: 'address_saved',
      desc: '',
      args: [],
    );
  }

  /// `Cart cleared`
  String get cart_cleared {
    return Intl.message(
      'Cart cleared',
      name: 'cart_cleared',
      desc: '',
      args: [],
    );
  }

  /// `Cash on Delivery`
  String get cash_on_delivery {
    return Intl.message(
      'Cash on Delivery',
      name: 'cash_on_delivery',
      desc: '',
      args: [],
    );
  }

  /// `Pay in cash when your order arrives`
  String get cash_on_delivery_message {
    return Intl.message(
      'Pay in cash when your order arrives',
      name: 'cash_on_delivery_message',
      desc: '',
      args: [],
    );
  }

  /// `Checkout`
  String get checkout {
    return Intl.message('Checkout', name: 'checkout', desc: '', args: []);
  }

  /// `Choose a Saved Address`
  String get choose_saved_address {
    return Intl.message(
      'Choose a Saved Address',
      name: 'choose_saved_address',
      desc: '',
      args: [],
    );
  }

  /// `Clear Cart`
  String get clear_cart {
    return Intl.message('Clear Cart', name: 'clear_cart', desc: '', args: []);
  }

  /// `Remove all items from your cart?`
  String get clear_cart_confirmation {
    return Intl.message(
      'Remove all items from your cart?',
      name: 'clear_cart_confirmation',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Order`
  String get confirm_order {
    return Intl.message(
      'Confirm Order',
      name: 'confirm_order',
      desc: '',
      args: [],
    );
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Delete Address`
  String get delete_address {
    return Intl.message(
      'Delete Address',
      name: 'delete_address',
      desc: '',
      args: [],
    );
  }

  /// `Delete this saved address?`
  String get delete_address_confirmation {
    return Intl.message(
      'Delete this saved address?',
      name: 'delete_address_confirmation',
      desc: '',
      args: [],
    );
  }

  /// `Delivery Address`
  String get delivery_address {
    return Intl.message(
      'Delivery Address',
      name: 'delivery_address',
      desc: '',
      args: [],
    );
  }

  /// `Delivery Fee`
  String get delivery_fee {
    return Intl.message(
      'Delivery Fee',
      name: 'delivery_fee',
      desc: '',
      args: [],
    );
  }

  String get free_delivery {
    return Intl.message('Free', name: 'free_delivery', desc: '', args: []);
  }

  /// `Delivery Time`
  String get delivery_time {
    return Intl.message(
      'Delivery Time',
      name: 'delivery_time',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message('Edit', name: 'edit', desc: '', args: []);
  }

  /// `Edit Address`
  String get edit_address {
    return Intl.message(
      'Edit Address',
      name: 'edit_address',
      desc: '',
      args: [],
    );
  }

  /// `Email cannot be changed here`
  String get email_read_only_note {
    return Intl.message(
      'Email cannot be changed here',
      name: 'email_read_only_note',
      desc: '',
      args: [],
    );
  }

  /// `Add some fresh fruit to get started`
  String get empty_cart_message {
    return Intl.message(
      'Add some fresh fruit to get started',
      name: 'empty_cart_message',
      desc: '',
      args: [],
    );
  }

  /// `Minimum order is`
  String get min_order_notice {
    return Intl.message(
      'Minimum order is',
      name: 'min_order_notice',
      desc: '',
      args: [],
    );
  }

  /// `No saved addresses yet`
  String get no_saved_addresses {
    return Intl.message(
      'No saved addresses yet',
      name: 'no_saved_addresses',
      desc: '',
      args: [],
    );
  }

  /// `Could not place the order`
  String get order_failed {
    return Intl.message(
      'Could not place the order',
      name: 'order_failed',
      desc: '',
      args: [],
    );
  }

  /// `Order Placed Successfully`
  String get order_success {
    return Intl.message(
      'Order Placed Successfully',
      name: 'order_success',
      desc: '',
      args: [],
    );
  }

  /// `We will deliver it at your chosen time. Pay in cash on delivery.`
  String get order_success_message {
    return Intl.message(
      'We will deliver it at your chosen time. Pay in cash on delivery.',
      name: 'order_success_message',
      desc: '',
      args: [],
    );
  }

  /// `Order Summary`
  String get order_summary {
    return Intl.message(
      'Order Summary',
      name: 'order_summary',
      desc: '',
      args: [],
    );
  }

  /// `Password must be at least 6 characters`
  String get password_too_short {
    return Intl.message(
      'Password must be at least 6 characters',
      name: 'password_too_short',
      desc: '',
      args: [],
    );
  }

  /// `Payment Method`
  String get payment_method {
    return Intl.message(
      'Payment Method',
      name: 'payment_method',
      desc: '',
      args: [],
    );
  }

  /// `Profile updated`
  String get profile_updated {
    return Intl.message(
      'Profile updated',
      name: 'profile_updated',
      desc: '',
      args: [],
    );
  }

  /// `This field is required`
  String get required_field {
    return Intl.message(
      'This field is required',
      name: 'required_field',
      desc: '',
      args: [],
    );
  }

  /// `Save this address for next time`
  String get save_address_for_next_time {
    return Intl.message(
      'Save this address for next time',
      name: 'save_address_for_next_time',
      desc: '',
      args: [],
    );
  }

  /// `Saved Addresses`
  String get saved_addresses {
    return Intl.message(
      'Saved Addresses',
      name: 'saved_addresses',
      desc: '',
      args: [],
    );
  }

  /// `Subtotal`
  String get subtotal {
    return Intl.message('Subtotal', name: 'subtotal', desc: '', args: []);
  }

  /// `Today`
  String get today {
    return Intl.message('Today', name: 'today', desc: '', args: []);
  }

  /// `Tomorrow`
  String get tomorrow {
    return Intl.message('Tomorrow', name: 'tomorrow', desc: '', args: []);
  }

  /// `Received`
  String get order_status_received {
    return Intl.message(
      'Received',
      name: 'order_status_received',
      desc: '',
      args: [],
    );
  }

  /// `Preparing`
  String get order_status_preparing {
    return Intl.message(
      'Preparing',
      name: 'order_status_preparing',
      desc: '',
      args: [],
    );
  }

  /// `On the way`
  String get order_status_on_the_way {
    return Intl.message(
      'On the way',
      name: 'order_status_on_the_way',
      desc: '',
      args: [],
    );
  }

  /// `Delivered`
  String get order_status_delivered {
    return Intl.message(
      'Delivered',
      name: 'order_status_delivered',
      desc: '',
      args: [],
    );
  }

  /// `Cancelled`
  String get order_status_cancelled {
    return Intl.message(
      'Cancelled',
      name: 'order_status_cancelled',
      desc: '',
      args: [],
    );
  }

  /// `Track Order`
  String get track_order {
    return Intl.message('Track Order', name: 'track_order', desc: '', args: []);
  }

  /// `Order Details`
  String get order_details {
    return Intl.message(
      'Order Details',
      name: 'order_details',
      desc: '',
      args: [],
    );
  }

  /// `Order Items`
  String get order_items {
    return Intl.message('Order Items', name: 'order_items', desc: '', args: []);
  }

  /// `Order`
  String get order_number {
    return Intl.message('Order', name: 'order_number', desc: '', args: []);
  }

  /// `Placed on`
  String get order_placed_on {
    return Intl.message(
      'Placed on',
      name: 'order_placed_on',
      desc: '',
      args: [],
    );
  }

  /// `Cancel Order`
  String get cancel_order {
    return Intl.message(
      'Cancel Order',
      name: 'cancel_order',
      desc: '',
      args: [],
    );
  }

  /// `Cancel this order? You can only cancel before preparation starts.`
  String get cancel_order_confirmation {
    return Intl.message(
      'Cancel this order? You can only cancel before preparation starts.',
      name: 'cancel_order_confirmation',
      desc: '',
      args: [],
    );
  }

  /// `Order cancelled`
  String get order_cancelled_success {
    return Intl.message(
      'Order cancelled',
      name: 'order_cancelled_success',
      desc: '',
      args: [],
    );
  }

  /// `Could not cancel the order`
  String get cancel_order_failed {
    return Intl.message(
      'Could not cancel the order',
      name: 'cancel_order_failed',
      desc: '',
      args: [],
    );
  }

  /// `Edit Order`
  String get edit_order {
    return Intl.message('Edit Order', name: 'edit_order', desc: '', args: []);
  }

  /// `Delivery note`
  String get address_note {
    return Intl.message(
      'Delivery note',
      name: 'address_note',
      desc: '',
      args: [],
    );
  }

  /// `e.g. Ring the bell twice`
  String get address_note_hint {
    return Intl.message(
      'e.g. Ring the bell twice',
      name: 'address_note_hint',
      desc: '',
      args: [],
    );
  }

  /// `Order updated`
  String get order_updated {
    return Intl.message(
      'Order updated',
      name: 'order_updated',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the order`
  String get order_update_failed {
    return Intl.message(
      'Could not update the order',
      name: 'order_update_failed',
      desc: '',
      args: [],
    );
  }

  /// `This order can no longer be edited or cancelled because preparation has started.`
  String get order_not_editable {
    return Intl.message(
      'This order can no longer be edited or cancelled because preparation has started.',
      name: 'order_not_editable',
      desc: '',
      args: [],
    );
  }

  /// `No orders yet`
  String get no_orders {
    return Intl.message('No orders yet', name: 'no_orders', desc: '', args: []);
  }

  /// `Your orders will appear here after you place one.`
  String get no_orders_message {
    return Intl.message(
      'Your orders will appear here after you place one.',
      name: 'no_orders_message',
      desc: '',
      args: [],
    );
  }

  /// `Could not load your orders`
  String get orders_load_failed {
    return Intl.message(
      'Could not load your orders',
      name: 'orders_load_failed',
      desc: '',
      args: [],
    );
  }

  /// `Address not available`
  String get address_not_available {
    return Intl.message(
      'Address not available',
      name: 'address_not_available',
      desc: '',
      args: [],
    );
  }

  /// `Delivery time not set`
  String get delivery_slot_not_set {
    return Intl.message(
      'Delivery time not set',
      name: 'delivery_slot_not_set',
      desc: '',
      args: [],
    );
  }

  /// `No notifications yet`
  String get notifications_empty {
    return Intl.message(
      'No notifications yet',
      name: 'notifications_empty',
      desc: '',
      args: [],
    );
  }

  /// `Updates about your orders will appear here.`
  String get notifications_empty_message {
    return Intl.message(
      'Updates about your orders will appear here.',
      name: 'notifications_empty_message',
      desc: '',
      args: [],
    );
  }

  /// `Could not load notifications`
  String get notifications_load_failed {
    return Intl.message(
      'Could not load notifications',
      name: 'notifications_load_failed',
      desc: '',
      args: [],
    );
  }

  /// `Mark all as read`
  String get mark_all_read {
    return Intl.message(
      'Mark all as read',
      name: 'mark_all_read',
      desc: '',
      args: [],
    );
  }

  /// `Unread`
  String get unread {
    return Intl.message('Unread', name: 'unread', desc: '', args: []);
  }

  /// `Order update`
  String get order_update_notification {
    return Intl.message(
      'Order update',
      name: 'order_update_notification',
      desc: '',
      args: [],
    );
  }

  /// `Push notifications`
  String get push_notifications {
    return Intl.message(
      'Push notifications',
      name: 'push_notifications',
      desc: '',
      args: [],
    );
  }

  /// `Get notified when your order status changes`
  String get push_notifications_subtitle {
    return Intl.message(
      'Get notified when your order status changes',
      name: 'push_notifications_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Enable notifications`
  String get enable_notifications {
    return Intl.message(
      'Enable notifications',
      name: 'enable_notifications',
      desc: '',
      args: [],
    );
  }

  /// `Turn on notifications to follow your order from preparation to delivery.`
  String get enable_notifications_message {
    return Intl.message(
      'Turn on notifications to follow your order from preparation to delivery.',
      name: 'enable_notifications_message',
      desc: '',
      args: [],
    );
  }

  /// `Not now`
  String get not_now {
    return Intl.message('Not now', name: 'not_now', desc: '', args: []);
  }

  /// `Notifications enabled`
  String get notifications_enabled {
    return Intl.message(
      'Notifications enabled',
      name: 'notifications_enabled',
      desc: '',
      args: [],
    );
  }

  /// `Notifications turned off`
  String get notifications_disabled {
    return Intl.message(
      'Notifications turned off',
      name: 'notifications_disabled',
      desc: '',
      args: [],
    );
  }

  /// `Notification permission was not granted`
  String get notification_permission_denied {
    return Intl.message(
      'Notification permission was not granted',
      name: 'notification_permission_denied',
      desc: '',
      args: [],
    );
  }

  String get coupon_and_points {
    return Intl.message(
      'Coupon & points',
      name: 'coupon_and_points',
      desc: '',
      args: [],
    );
  }

  String get coupon_code {
    return Intl.message('Coupon code', name: 'coupon_code', desc: '', args: []);
  }

  String get coupon_code_hint {
    return Intl.message(
      'Enter your coupon code',
      name: 'coupon_code_hint',
      desc: '',
      args: [],
    );
  }

  String get apply_coupon {
    return Intl.message('Apply', name: 'apply_coupon', desc: '', args: []);
  }

  String get remove_coupon {
    return Intl.message('Remove', name: 'remove_coupon', desc: '', args: []);
  }

  String get coupon_applied {
    return Intl.message(
      'Coupon applied',
      name: 'coupon_applied',
      desc: '',
      args: [],
    );
  }

  String get coupon_invalid {
    return Intl.message(
      'This coupon code is not valid',
      name: 'coupon_invalid',
      desc: '',
      args: [],
    );
  }

  String get coupon_expired {
    return Intl.message(
      'This coupon has expired',
      name: 'coupon_expired',
      desc: '',
      args: [],
    );
  }

  String get coupon_inactive {
    return Intl.message(
      'This coupon is not active',
      name: 'coupon_inactive',
      desc: '',
      args: [],
    );
  }

  String get coupon_below_minimum {
    return Intl.message(
      'Your order is below the minimum for this coupon',
      name: 'coupon_below_minimum',
      desc: '',
      args: [],
    );
  }

  String get coupon_discount {
    return Intl.message(
      'Coupon discount',
      name: 'coupon_discount',
      desc: '',
      args: [],
    );
  }

  String get loyalty_points {
    return Intl.message(
      'Loyalty points',
      name: 'loyalty_points',
      desc: '',
      args: [],
    );
  }

  String get points_unit {
    return Intl.message('points', name: 'points_unit', desc: '', args: []);
  }

  String get loyalty_discount {
    return Intl.message(
      'Points discount',
      name: 'loyalty_discount',
      desc: '',
      args: [],
    );
  }

  String get loyalty_earned {
    return Intl.message(
      'Points earned',
      name: 'loyalty_earned',
      desc: '',
      args: [],
    );
  }

  String get loyalty_no_points {
    return Intl.message(
      'You have no points yet. Earn points with every order.',
      name: 'loyalty_no_points',
      desc: '',
      args: [],
    );
  }

  String get loyalty_redeem_hint {
    return Intl.message(
      'Redeem up to',
      name: 'loyalty_redeem_hint',
      desc: '',
      args: [],
    );
  }

  String get loyalty_below_minimum {
    return Intl.message(
      'Points can be redeemed from 50 points, up to 20% of the order.',
      name: 'loyalty_below_minimum',
      desc: '',
      args: [],
    );
  }

  String get loyalty_explanation {
    return Intl.message(
      'Earn 1 point for every 10 EGP after discounts. Each point is worth 1 EGP when redeemed (from 50 points, up to 20% of the order).',
      name: 'loyalty_explanation',
      desc: '',
      args: [],
    );
  }

  String get gift_order {
    return Intl.message(
      'This is a gift',
      name: 'gift_order',
      desc: '',
      args: [],
    );
  }

  String get gift_order_hint {
    return Intl.message(
      'Add the recipient name and a message card',
      name: 'gift_order_hint',
      desc: '',
      args: [],
    );
  }

  String get gift_recipient {
    return Intl.message(
      'Recipient name',
      name: 'gift_recipient',
      desc: '',
      args: [],
    );
  }

  String get gift_recipient_required {
    return Intl.message(
      'Please enter the gift recipient name',
      name: 'gift_recipient_required',
      desc: '',
      args: [],
    );
  }

  String get gift_message {
    return Intl.message(
      'Message card',
      name: 'gift_message',
      desc: '',
      args: [],
    );
  }

  String get gift_message_hint {
    return Intl.message(
      'Write a short message (optional)',
      name: 'gift_message_hint',
      desc: '',
      args: [],
    );
  }

  String get reorder {
    return Intl.message('Reorder', name: 'reorder', desc: '', args: []);
  }

  String get reorder_confirmation {
    return Intl.message(
      'Add the items of this order to your cart? Quantities merge with what is already there.',
      name: 'reorder_confirmation',
      desc: '',
      args: [],
    );
  }

  String get reorder_added {
    return Intl.message(
      'Added to cart',
      name: 'reorder_added',
      desc: '',
      args: [],
    );
  }

  String get reorder_skipped {
    return Intl.message(
      'skipped items',
      name: 'reorder_skipped',
      desc: '',
      args: [],
    );
  }

  String get reorder_nothing_added {
    return Intl.message(
      'None of this order items could be added',
      name: 'reorder_nothing_added',
      desc: '',
      args: [],
    );
  }

  String get reorder_failed {
    return Intl.message(
      'Could not reorder. Please try again.',
      name: 'reorder_failed',
      desc: '',
      args: [],
    );
  }

  String get go_to_cart {
    return Intl.message('Go to cart', name: 'go_to_cart', desc: '', args: []);
  }

  String get stay_here {
    return Intl.message('Stay here', name: 'stay_here', desc: '', args: []);
  }

  String get weekly_basket {
    return Intl.message(
      'Weekly basket',
      name: 'weekly_basket',
      desc: '',
      args: [],
    );
  }

  String get weekly_basket_subtitle {
    return Intl.message(
      'A ready basket for the week, added to your cart in one tap',
      name: 'weekly_basket_subtitle',
      desc: '',
      args: [],
    );
  }

  String get basket_fallback_note {
    return Intl.message(
      'Composed from our best-selling and featured fruits at their real prices',
      name: 'basket_fallback_note',
      desc: '',
      args: [],
    );
  }

  String get basket_items_total {
    return Intl.message(
      'Items total',
      name: 'basket_items_total',
      desc: '',
      args: [],
    );
  }

  String get basket_stored_price {
    return Intl.message(
      'Basket price',
      name: 'basket_stored_price',
      desc: '',
      args: [],
    );
  }

  String get basket_price_note {
    return Intl.message(
      'Cart lines are priced at the real product prices shown',
      name: 'basket_price_note',
      desc: '',
      args: [],
    );
  }

  String get basket_missing_items {
    return Intl.message(
      'Unavailable items skipped',
      name: 'basket_missing_items',
      desc: '',
      args: [],
    );
  }

  String get add_basket_to_cart {
    return Intl.message(
      'Add basket to cart',
      name: 'add_basket_to_cart',
      desc: '',
      args: [],
    );
  }

  String get basket_added {
    return Intl.message(
      'Basket added to cart',
      name: 'basket_added',
      desc: '',
      args: [],
    );
  }

  String get view_basket {
    return Intl.message('View basket', name: 'view_basket', desc: '', args: []);
  }

  String get no_basket_available {
    return Intl.message(
      'No weekly basket is available right now',
      name: 'no_basket_available',
      desc: '',
      args: [],
    );
  }

  String get harvest_of_today {
    return Intl.message(
      "Today's harvest",
      name: 'harvest_of_today',
      desc: '',
      args: [],
    );
  }

  String get harvested_today {
    return Intl.message(
      'Harvested today',
      name: 'harvested_today',
      desc: '',
      args: [],
    );
  }

  String get harvested_yesterday {
    return Intl.message(
      'Harvested yesterday',
      name: 'harvested_yesterday',
      desc: '',
      args: [],
    );
  }

  String get origin_label {
    return Intl.message('Origin', name: 'origin_label', desc: '', args: []);
  }

  String get seasonal_offers {
    return Intl.message(
      'Seasonal offers',
      name: 'seasonal_offers',
      desc: '',
      args: [],
    );
  }

  String get offer_ends_in {
    return Intl.message('Ends in', name: 'offer_ends_in', desc: '', args: []);
  }

  String get countdown_days {
    return Intl.message('d', name: 'countdown_days', desc: '', args: []);
  }

  String get countdown_hours {
    return Intl.message('h', name: 'countdown_hours', desc: '', args: []);
  }

  String get countdown_minutes {
    return Intl.message('m', name: 'countdown_minutes', desc: '', args: []);
  }

  String get ripeness_choice {
    return Intl.message(
      'How ripe do you want it?',
      name: 'ripeness_choice',
      desc: '',
      args: [],
    );
  }

  String get ripeness_ready {
    return Intl.message(
      'Ready to eat',
      name: 'ripeness_ready',
      desc: '',
      args: [],
    );
  }

  String get ripeness_ripen_at_home {
    return Intl.message(
      'Ripen at home',
      name: 'ripeness_ripen_at_home',
      desc: '',
      args: [],
    );
  }

  String get unit_choice {
    return Intl.message(
      'Selling unit',
      name: 'unit_choice',
      desc: '',
      args: [],
    );
  }

  String get unit_kg {
    return Intl.message('kg', name: 'unit_kg', desc: '', args: []);
  }

  String get unit_piece {
    return Intl.message('piece', name: 'unit_piece', desc: '', args: []);
  }

  String get per_kg {
    return Intl.message('per kg', name: 'per_kg', desc: '', args: []);
  }

  String get per_piece {
    return Intl.message('per piece', name: 'per_piece', desc: '', args: []);
  }

  String get ripeness_tip {
    return Intl.message(
      'Ripeness tip',
      name: 'ripeness_tip',
      desc: '',
      args: [],
    );
  }

  String get storage_tip {
    return Intl.message('Storage tip', name: 'storage_tip', desc: '', args: []);
  }

  String get rate_your_order {
    return Intl.message(
      'Rate your order',
      name: 'rate_your_order',
      desc: '',
      args: [],
    );
  }

  String get rate_product_hint {
    return Intl.message(
      'Write your review (optional)',
      name: 'rate_product_hint',
      desc: '',
      args: [],
    );
  }

  String get submit_review {
    return Intl.message(
      'Submit review',
      name: 'submit_review',
      desc: '',
      args: [],
    );
  }

  String get review_submitted {
    return Intl.message(
      'Thanks! Your review was submitted',
      name: 'review_submitted',
      desc: '',
      args: [],
    );
  }

  String get review_already_submitted {
    return Intl.message(
      'You reviewed this item',
      name: 'review_already_submitted',
      desc: '',
      args: [],
    );
  }

  String get review_submit_failed {
    return Intl.message(
      'Could not submit the review. Please try again.',
      name: 'review_submit_failed',
      desc: '',
      args: [],
    );
  }

  String get review_photo_note {
    return Intl.message(
      'You can attach a photo of the fruit you received to your review',
      name: 'review_photo_note',
      desc: '',
      args: [],
    );
  }

  String get review_add_photo {
    return Intl.message(
      'Add a photo',
      name: 'review_add_photo',
      desc: '',
      args: [],
    );
  }

  String get review_photo_gallery {
    return Intl.message(
      'From gallery',
      name: 'review_photo_gallery',
      desc: '',
      args: [],
    );
  }

  String get review_photo_camera {
    return Intl.message(
      'Take a photo',
      name: 'review_photo_camera',
      desc: '',
      args: [],
    );
  }

  String get review_remove_photo {
    return Intl.message(
      'Remove photo',
      name: 'review_remove_photo',
      desc: '',
      args: [],
    );
  }

  String get review_photo_too_large {
    return Intl.message(
      'That photo is too large, pick a smaller one',
      name: 'review_photo_too_large',
      desc: '',
      args: [],
    );
  }

  String get review_photo_pick_failed {
    return Intl.message(
      'Could not open that photo, please try again',
      name: 'review_photo_pick_failed',
      desc: '',
      args: [],
    );
  }

  String get admin_seed_categories {
    return Intl.message(
      'Seed categories',
      name: 'admin_seed_categories',
      desc: '',
      args: [],
    );
  }

  String get admin_seed_done_prefix {
    return Intl.message(
      'Seeded',
      name: 'admin_seed_done_prefix',
      desc: '',
      args: [],
    );
  }

  String get admin_seed_done_suffix {
    return Intl.message(
      'categories',
      name: 'admin_seed_done_suffix',
      desc: '',
      args: [],
    );
  }

  String get admin_empty_guided {
    return Intl.message(
      'Start here: seed the categories, then add your first product with its real price and photo.',
      name: 'admin_empty_guided',
      desc: '',
      args: [],
    );
  }

  String get catalog_empty_message {
    return Intl.message(
      'The shop is being stocked. Check back soon — no products are listed yet.',
      name: 'catalog_empty_message',
      desc: '',
      args: [],
    );
  }

  String get increase_quantity {
    return Intl.message(
      'Increase quantity',
      name: 'increase_quantity',
      desc: '',
      args: [],
    );
  }

  String get decrease_quantity {
    return Intl.message(
      'Decrease quantity',
      name: 'decrease_quantity',
      desc: '',
      args: [],
    );
  }

  String get terms_of_use {
    return Intl.message(
      'Terms of Use',
      name: 'terms_of_use',
      desc: '',
      args: [],
    );
  }

  String get out_of_stock {
    return Intl.message(
      'Out of stock',
      name: 'out_of_stock',
      desc: '',
      args: [],
    );
  }

  String get stock_left_prefix {
    return Intl.message('Only', name: 'stock_left_prefix', desc: '', args: []);
  }

  String get stock_left_suffix {
    return Intl.message('left', name: 'stock_left_suffix', desc: '', args: []);
  }

  String get min_order_remaining_prefix {
    return Intl.message(
      'Add',
      name: 'min_order_remaining_prefix',
      desc: '',
      args: [],
    );
  }

  String get min_order_remaining_suffix {
    return Intl.message(
      'more to reach the minimum order',
      name: 'min_order_remaining_suffix',
      desc: '',
      args: [],
    );
  }

  String get tip_banana_ripeness {
    return Intl.message(
      'Yellow with a few brown spots means sweet and ready; green bananas ripen in 2-3 days at room temperature.',
      name: 'tip_banana_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_banana_storage {
    return Intl.message(
      'Keep at room temperature away from other fruit; refrigerate only once ripe to slow browning.',
      name: 'tip_banana_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_mango_ripeness {
    return Intl.message(
      'A ripe mango gives slightly to gentle pressure and smells sweet near the stem.',
      name: 'tip_mango_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_mango_storage {
    return Intl.message(
      'Ripen at room temperature, then refrigerate and eat within a few days.',
      name: 'tip_mango_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_avocado_ripeness {
    return Intl.message(
      'Ready when it yields to gentle pressure in your palm; hard fruit needs a few days.',
      name: 'tip_avocado_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_avocado_storage {
    return Intl.message(
      'Ripen on the counter; once ripe, refrigerate to hold it for a few more days.',
      name: 'tip_avocado_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_berries_ripeness {
    return Intl.message(
      'Berries do not ripen after picking; choose deep, even color with no soft spots.',
      name: 'tip_berries_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_berries_storage {
    return Intl.message(
      'Refrigerate unwashed in a breathable container and wash just before eating.',
      name: 'tip_berries_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_citrus_ripeness {
    return Intl.message(
      'Citrus is picked ripe; heavier fruit for its size is juicier.',
      name: 'tip_citrus_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_citrus_storage {
    return Intl.message(
      'Keep at room temperature for a week, or refrigerate for longer storage.',
      name: 'tip_citrus_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_melon_ripeness {
    return Intl.message(
      'A ripe melon smells sweet at the blossom end and sounds hollow when tapped.',
      name: 'tip_melon_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_melon_storage {
    return Intl.message(
      'Keep whole at room temperature; refrigerate once cut and cover the flesh.',
      name: 'tip_melon_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_apple_pear_ripeness {
    return Intl.message(
      'Apples are ready firm and crisp; pears ripen from the inside, so check near the stem.',
      name: 'tip_apple_pear_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_apple_pear_storage {
    return Intl.message(
      'Refrigerate in the crisper drawer away from strong-smelling foods.',
      name: 'tip_apple_pear_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_stone_ripeness {
    return Intl.message(
      'Ripe stone fruit is fragrant and gives slightly; avoid hard, green-tinged fruit.',
      name: 'tip_stone_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_stone_storage {
    return Intl.message(
      'Ripen at room temperature, then refrigerate and eat within 2-3 days.',
      name: 'tip_stone_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_grapes_ripeness {
    return Intl.message(
      'Grapes do not ripen after picking; plump, firmly attached berries are freshest.',
      name: 'tip_grapes_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_grapes_storage {
    return Intl.message(
      'Refrigerate unwashed in a ventilated bag and rinse before eating.',
      name: 'tip_grapes_storage',
      desc: '',
      args: [],
    );
  }

  String get tip_generic_ripeness {
    return Intl.message(
      'Ripe fruit usually smells sweet and gives slightly to gentle pressure.',
      name: 'tip_generic_ripeness',
      desc: '',
      args: [],
    );
  }

  String get tip_generic_storage {
    return Intl.message(
      'Keep at room temperature until ripe, then refrigerate to keep it fresh longer.',
      name: 'tip_generic_storage',
      desc: '',
      args: [],
    );
  }

  String get admin_title {
    return Intl.message('Admin', name: 'admin_title', desc: '', args: []);
  }

  String get admin_products {
    return Intl.message('Products', name: 'admin_products', desc: '', args: []);
  }

  String get admin_orders {
    return Intl.message('Orders', name: 'admin_orders', desc: '', args: []);
  }

  String get admin_coupons {
    return Intl.message('Coupons', name: 'admin_coupons', desc: '', args: []);
  }

  String get admin_baskets {
    return Intl.message('Baskets', name: 'admin_baskets', desc: '', args: []);
  }

  String get admin_denied_title {
    return Intl.message(
      'Admin access only',
      name: 'admin_denied_title',
      desc: '',
      args: [],
    );
  }

  String get admin_denied_message {
    return Intl.message(
      'This area is for store admins. If you should have access, ask the owner to enable it on your account.',
      name: 'admin_denied_message',
      desc: '',
      args: [],
    );
  }

  String get admin_checking {
    return Intl.message(
      'Checking access\u2026',
      name: 'admin_checking',
      desc: '',
      args: [],
    );
  }

  String get admin_saved {
    return Intl.message(
      'Saved successfully',
      name: 'admin_saved',
      desc: '',
      args: [],
    );
  }

  String get admin_failed {
    return Intl.message(
      'Something went wrong. Check your connection and try again.',
      name: 'admin_failed',
      desc: '',
      args: [],
    );
  }

  String get admin_empty_products {
    return Intl.message(
      'No products yet. Add the first one.',
      name: 'admin_empty_products',
      desc: '',
      args: [],
    );
  }

  String get admin_empty_orders {
    return Intl.message(
      'No orders in this state.',
      name: 'admin_empty_orders',
      desc: '',
      args: [],
    );
  }

  String get admin_empty_coupons {
    return Intl.message(
      'No coupons yet. Create the first one.',
      name: 'admin_empty_coupons',
      desc: '',
      args: [],
    );
  }

  String get admin_empty_baskets {
    return Intl.message(
      'No weekly baskets yet. Create the first one.',
      name: 'admin_empty_baskets',
      desc: '',
      args: [],
    );
  }

  String get admin_search_products {
    return Intl.message(
      'Search by name or code',
      name: 'admin_search_products',
      desc: '',
      args: [],
    );
  }

  String get admin_add_product {
    return Intl.message(
      'Add product',
      name: 'admin_add_product',
      desc: '',
      args: [],
    );
  }

  String get admin_edit_product {
    return Intl.message(
      'Edit product',
      name: 'admin_edit_product',
      desc: '',
      args: [],
    );
  }

  String get admin_add_coupon {
    return Intl.message(
      'Add coupon',
      name: 'admin_add_coupon',
      desc: '',
      args: [],
    );
  }

  String get admin_edit_coupon {
    return Intl.message(
      'Edit coupon',
      name: 'admin_edit_coupon',
      desc: '',
      args: [],
    );
  }

  String get admin_add_basket {
    return Intl.message(
      'Add basket',
      name: 'admin_add_basket',
      desc: '',
      args: [],
    );
  }

  String get admin_edit_basket {
    return Intl.message(
      'Edit basket',
      name: 'admin_edit_basket',
      desc: '',
      args: [],
    );
  }

  String get admin_name {
    return Intl.message('Name', name: 'admin_name', desc: '', args: []);
  }

  String get admin_name_ar {
    return Intl.message(
      'Name (Arabic)',
      name: 'admin_name_ar',
      desc: '',
      args: [],
    );
  }

  String get admin_name_en {
    return Intl.message(
      'Name (English)',
      name: 'admin_name_en',
      desc: '',
      args: [],
    );
  }

  String get admin_code {
    return Intl.message('Code', name: 'admin_code', desc: '', args: []);
  }

  String get admin_price {
    return Intl.message('Price (EGP)', name: 'admin_price', desc: '', args: []);
  }

  String get admin_image_url {
    return Intl.message(
      'Image URL',
      name: 'admin_image_url',
      desc: '',
      args: [],
    );
  }

  String get admin_stock {
    return Intl.message(
      'Stock quantity (optional)',
      name: 'admin_stock',
      desc: '',
      args: [],
    );
  }

  String get admin_stock_list {
    return Intl.message('Stock', name: 'admin_stock_list', desc: '', args: []);
  }

  String get admin_description {
    return Intl.message(
      'Description',
      name: 'admin_description',
      desc: '',
      args: [],
    );
  }

  String get admin_unit {
    return Intl.message('Selling unit', name: 'admin_unit', desc: '', args: []);
  }

  String get admin_unit_none {
    return Intl.message('Not set', name: 'admin_unit_none', desc: '', args: []);
  }

  String get admin_unit_kg {
    return Intl.message('Kilogram', name: 'admin_unit_kg', desc: '', args: []);
  }

  String get admin_unit_piece {
    return Intl.message('Piece', name: 'admin_unit_piece', desc: '', args: []);
  }

  String get admin_price_per_kg {
    return Intl.message(
      'Price per kg (optional)',
      name: 'admin_price_per_kg',
      desc: '',
      args: [],
    );
  }

  String get admin_price_per_piece {
    return Intl.message(
      'Price per piece (optional)',
      name: 'admin_price_per_piece',
      desc: '',
      args: [],
    );
  }

  String get admin_offer_price {
    return Intl.message(
      'Offer price (optional)',
      name: 'admin_offer_price',
      desc: '',
      args: [],
    );
  }

  String get admin_offer_ends {
    return Intl.message(
      'Offer ends (YYYY-MM-DD, optional)',
      name: 'admin_offer_ends',
      desc: '',
      args: [],
    );
  }

  String get admin_harvest_date {
    return Intl.message(
      'Harvest date (YYYY-MM-DD, optional)',
      name: 'admin_harvest_date',
      desc: '',
      args: [],
    );
  }

  String get admin_origin_ar {
    return Intl.message(
      'Origin / governorate (Arabic)',
      name: 'admin_origin_ar',
      desc: '',
      args: [],
    );
  }

  String get admin_origin_en {
    return Intl.message(
      'Origin / governorate (English)',
      name: 'admin_origin_en',
      desc: '',
      args: [],
    );
  }

  String get admin_featured {
    return Intl.message('Featured', name: 'admin_featured', desc: '', args: []);
  }

  String get admin_active {
    return Intl.message(
      'Active in store',
      name: 'admin_active',
      desc: '',
      args: [],
    );
  }

  String get admin_inactive {
    return Intl.message(
      'Hidden from store',
      name: 'admin_inactive',
      desc: '',
      args: [],
    );
  }

  String get admin_organic {
    return Intl.message('Organic', name: 'admin_organic', desc: '', args: []);
  }

  String get admin_seasonal_offer {
    return Intl.message(
      'Seasonal offer',
      name: 'admin_seasonal_offer',
      desc: '',
      args: [],
    );
  }

  String get admin_delete_confirm {
    return Intl.message(
      'Delete this item permanently?',
      name: 'admin_delete_confirm',
      desc: '',
      args: [],
    );
  }

  String get admin_percent_off {
    return Intl.message(
      'Percent off % (optional)',
      name: 'admin_percent_off',
      desc: '',
      args: [],
    );
  }

  String get admin_fixed_off {
    return Intl.message(
      'Fixed amount off EGP (optional)',
      name: 'admin_fixed_off',
      desc: '',
      args: [],
    );
  }

  String get admin_min_subtotal {
    return Intl.message(
      'Minimum subtotal (EGP)',
      name: 'admin_min_subtotal',
      desc: '',
      args: [],
    );
  }

  String get admin_max_discount {
    return Intl.message(
      'Max discount cap (optional)',
      name: 'admin_max_discount',
      desc: '',
      args: [],
    );
  }

  String get admin_expires_at {
    return Intl.message(
      'Expiry (YYYY-MM-DD, optional)',
      name: 'admin_expires_at',
      desc: '',
      args: [],
    );
  }

  String get admin_coupon_active {
    return Intl.message(
      'Coupon active',
      name: 'admin_coupon_active',
      desc: '',
      args: [],
    );
  }

  String get admin_deactivate {
    return Intl.message(
      'Deactivate',
      name: 'admin_deactivate',
      desc: '',
      args: [],
    );
  }

  String get admin_basket_id {
    return Intl.message(
      'Basket id',
      name: 'admin_basket_id',
      desc: '',
      args: [],
    );
  }

  String get admin_basket_items {
    return Intl.message(
      'Items, one per line: code or code x quantity',
      name: 'admin_basket_items',
      desc: '',
      args: [],
    );
  }

  String get admin_basket_price {
    return Intl.message(
      'Basket price (optional)',
      name: 'admin_basket_price',
      desc: '',
      args: [],
    );
  }

  String get admin_order_status_change {
    return Intl.message(
      'Change status',
      name: 'admin_order_status_change',
      desc: '',
      args: [],
    );
  }

  String get admin_order_status_confirm {
    return Intl.message(
      'Move this order to the new status? The customer will see the update.',
      name: 'admin_order_status_confirm',
      desc: '',
      args: [],
    );
  }

  String get admin_all_statuses {
    return Intl.message('All', name: 'admin_all_statuses', desc: '', args: []);
  }

  String get admin_cash_on_delivery {
    return Intl.message(
      'Cash on delivery',
      name: 'admin_cash_on_delivery',
      desc: '',
      args: [],
    );
  }

  String get admin_err_name {
    return Intl.message(
      'A name is required',
      name: 'admin_err_name',
      desc: '',
      args: [],
    );
  }

  String get admin_err_code {
    return Intl.message(
      'A code without spaces is required',
      name: 'admin_err_code',
      desc: '',
      args: [],
    );
  }

  String get admin_err_price {
    return Intl.message(
      'Enter a price greater than zero',
      name: 'admin_err_price',
      desc: '',
      args: [],
    );
  }

  String get admin_err_stock {
    return Intl.message(
      'Stock cannot be negative',
      name: 'admin_err_stock',
      desc: '',
      args: [],
    );
  }

  String get admin_err_image {
    return Intl.message(
      'Image URL must start with http:// or https://',
      name: 'admin_err_image',
      desc: '',
      args: [],
    );
  }

  String get admin_err_offer {
    return Intl.message(
      'Offer price must be positive and below the price',
      name: 'admin_err_offer',
      desc: '',
      args: [],
    );
  }

  String get admin_err_date {
    return Intl.message(
      'Enter a valid date like 2026-12-31',
      name: 'admin_err_date',
      desc: '',
      args: [],
    );
  }

  String get admin_err_coupon_discount {
    return Intl.message(
      'Set a percent or a fixed discount',
      name: 'admin_err_coupon_discount',
      desc: '',
      args: [],
    );
  }

  String get admin_err_coupon_percent {
    return Intl.message(
      'Percent must be between 1 and 100',
      name: 'admin_err_coupon_percent',
      desc: '',
      args: [],
    );
  }

  String get admin_err_coupon_amount {
    return Intl.message(
      'Amounts cannot be negative or zero here',
      name: 'admin_err_coupon_amount',
      desc: '',
      args: [],
    );
  }

  String get admin_err_basket_items {
    return Intl.message(
      'Add at least one item line: code or code x quantity',
      name: 'admin_err_basket_items',
      desc: '',
      args: [],
    );
  }

  String get gate_force_update_title {
    return Intl.message(
      'Please update Fakahani',
      name: 'gate_force_update_title',
      desc: '',
      args: [],
    );
  }

  String get gate_force_update_message {
    return Intl.message(
      'This version is no longer supported. Update the app to keep ordering fresh fruit.',
      name: 'gate_force_update_message',
      desc: '',
      args: [],
    );
  }

  String get gate_maintenance_title {
    return Intl.message(
      'We are doing maintenance',
      name: 'gate_maintenance_title',
      desc: '',
      args: [],
    );
  }

  String get gate_maintenance_message {
    return Intl.message(
      'Fakahani is briefly unavailable while we improve it. Please try again soon.',
      name: 'gate_maintenance_message',
      desc: '',
      args: [],
    );
  }

  String get gate_retry {
    return Intl.message('Check again', name: 'gate_retry', desc: '', args: []);
  }

  String get admin_confirm {
    return Intl.message('Confirm', name: 'admin_confirm', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
