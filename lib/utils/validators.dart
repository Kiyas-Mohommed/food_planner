import 'messages.dart';

class Validators {
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required.';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required.';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text);
    if (!valid) return 'Enter a valid email.';
    return null;
  }

  // Register: at least 6 characters.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 6) return Messages.weakPassword;
    return null;
  }

  // Login: only check that something was typed.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    return null;
  }
}