import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class AuthState {
  final bool isAuthenticated;
  final bool hasBiometric;
  final bool hasPin;

  const AuthState({
    this.isAuthenticated = false,
    this.hasBiometric = false,
    this.hasPin = false,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? hasBiometric,
    bool? hasPin,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      hasBiometric: hasBiometric ?? this.hasBiometric,
      hasPin: hasPin ?? this.hasPin,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuth;

  static const _pinKey = 'my_cycle_pin_hash';

  AuthNotifier()
      : _storage = const FlutterSecureStorage(),
        _localAuth = LocalAuthentication(),
        super(const AuthState());

  Future<void> initialize() async {
    final pinHash = await _storage.read(key: _pinKey);
    final canBiometric = await _localAuth.canCheckBiometrics;
    state = state.copyWith(
      hasPin: pinHash != null,
      hasBiometric: canBiometric,
    );
  }

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    return sha256.convert(bytes).toString();
  }

  Future<void> setPin(String pin) async {
    final hash = _hashPin(pin);
    await _storage.write(key: _pinKey, value: hash);
    state = state.copyWith(hasPin: true, isAuthenticated: true);
  }

  Future<bool> verifyPin(String pin) async {
    final storedHash = await _storage.read(key: _pinKey);
    if (storedHash == null) return false;

    final inputHash = _hashPin(pin);
    final isValid = inputHash == storedHash;

    if (isValid) {
      state = state.copyWith(isAuthenticated: true);
    }

    return isValid;
  }

  Future<bool> authenticateWithBiometric() async {
    try {
      final canBiometric = await _localAuth.canCheckBiometrics;
      if (!canBiometric) return false;

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Déverrouillez My Cycle',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (didAuthenticate) {
        state = state.copyWith(isAuthenticated: true);
      }

      return didAuthenticate;
    } catch (_) {
      return false;
    }
  }

  Future<void> changePin(String newPin) async {
    await setPin(newPin);
  }

  void lock() {
    state = state.copyWith(isAuthenticated: false);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(),
);
