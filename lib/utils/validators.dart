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

  static String? listName(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'List name is required.';
    if (text.length > 40) return 'Use 40 characters or fewer.';
    return null;
  }

  static String? listDescription(String? value) {
    if ((value?.trim().length ?? 0) > 100) {
      return 'Use 100 characters or fewer.';
    }
    return null;
  }
}