import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client.dart';

class AuthState {
  final String? token;
  final String? email;
  final bool requiresEmailVerification;
  final bool requiresTwoFactor;
  final String? message;
  const AuthState({
    this.token,
    this.email,
    this.requiresEmailVerification = false,
    this.requiresTwoFactor = false,
    this.message,
  });

  bool get isAuthenticated => token != null;
  bool get needsEmailVerification => requiresEmailVerification;
  bool get needsTwoFactor => requiresTwoFactor;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient api;
  AuthNotifier(this.api) : super(const AuthState()) {
    api.addAuthInterceptor(onUnauthorized: () {
      logout();
    });
  }

  Future<void> register(String email, String password) async {
    final res = await api.register(email: email, password: password);
    final data = Map<String, dynamic>.from(res.data as Map);
    
    if (data['requires_email_verification'] == true) {
      state = AuthState(
        email: email,
        requiresEmailVerification: true,
        message: data['message'] as String?,
      );
    } else if (data['access_token'] != null) {
      state = AuthState(
        token: data['access_token'] as String,
        email: email,
      );
      _applyTokenToDio();
    }
  }

  Future<void> login(String email, String password, {String? twoFactorCode}) async {
    final res = await api.login(email: email, password: password, twoFactorCode: twoFactorCode);
    final data = Map<String, dynamic>.from(res.data as Map);
    
    if (data['requires_email_verification'] == true) {
      state = AuthState(
        email: email,
        requiresEmailVerification: true,
        message: data['message'] as String?,
      );
    } else if (data['requires_two_factor'] == true) {
      state = AuthState(
        email: email,
        requiresTwoFactor: true,
        message: data['message'] as String?,
      );
    } else if (data['access_token'] != null) {
      state = AuthState(
        token: data['access_token'] as String,
        email: email,
      );
      _applyTokenToDio();
    }
  }

  void logout() {
    state = const AuthState();
    api.dio.options.headers.remove('Authorization');
  }

  Future<void> verifyEmail(String token) async {
    final res = await api.verifyEmail(token: token);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(
      email: state.email,
      message: data['message'] as String?,
    );
  }

  Future<void> resendVerification(String email) async {
    final res = await api.resendVerification(email: email);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(
      email: email,
      message: data['message'] as String?,
    );
  }

  Future<void> requestPasswordReset(String email) async {
    final res = await api.requestPasswordReset(email: email);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(
      message: data['message'] as String?,
    );
  }

  Future<void> resetPassword(String token, String newPassword) async {
    final res = await api.resetPassword(token: token, newPassword: newPassword);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(
      message: data['message'] as String?,
    );
  }

  Future<Map<String, dynamic>> setup2FA(String password) async {
    final res = await api.setup2FA(password: password);
    return Map<String, dynamic>.from(res.data as Map);
  }

  Future<void> verify2FA(String code) async {
    final res = await api.verify2FA(code: code);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(
      token: state.token,
      email: state.email,
      message: data['message'] as String?,
    );
  }

  Future<void> disable2FA(String password, String code) async {
    final res = await api.disable2FA(password: password, code: code);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(
      token: state.token,
      email: state.email,
      message: data['message'] as String?,
    );
  }

  void _applyTokenToDio() {
    final t = state.token;
    if (t != null && t.isNotEmpty) {
      api.dio.options.headers['Authorization'] = 'Bearer $t';
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final api = ref.read(apiClientProvider);
  return AuthNotifier(api);
});
