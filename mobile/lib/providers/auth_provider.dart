import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client.dart';

class AuthState {
  final String? token;
  final String? email;
  const AuthState({this.token, this.email});

  bool get isAuthenticated => token != null;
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
    state = AuthState(token: data['access_token'] as String?, email: email);
    _applyTokenToDio();
  }

  Future<void> login(String email, String password) async {
    final res = await api.login(email: email, password: password);
    final data = Map<String, dynamic>.from(res.data as Map);
    state = AuthState(token: data['access_token'] as String?, email: email);
    _applyTokenToDio();
  }

  void logout() {
    state = const AuthState();
    api.dio.options.headers.remove('Authorization');
  }

  void _applyTokenToDio() {
    final t = state.token;
    if (t != null && t.isNotEmpty) {
      api.dio.options.headers['Authorization'] = 'Bearer ' + t;
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final api = ref.read(apiClientProvider);
  return AuthNotifier(api);
});


