import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../utils/messages.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _service;
  AuthViewModel(this._service);

  bool _loading = false;
  bool get loading => _loading;

  Stream<User?> get authChanges => _service.authChanges;

  // Each method returns null on success, or an error message.
  Future<String?> login(String email, String password) {
    return _run(() => _service.login(email.trim(), password));
  }

  Future<String?> register(String name, String email, String password) {
    return _run(() => _service.register(name.trim(), email.trim(), password));
  }

  Future<void> logout() => _service.logout();

  Future<String?> _run(Future<void> Function() action) async {
    _loading = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on FirebaseAuthException catch (e) {
      return _messageFor(e.code);
    } catch (_) {
      return Messages.generic;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String _messageFor(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return Messages.wrongLogin;
      case 'email-already-in-use':
        return Messages.emailInUse;
      case 'weak-password':
        return Messages.weakPassword;
      case 'network-request-failed':
        return Messages.noInternet;
      default:
        return Messages.generic;
    }
  }
}