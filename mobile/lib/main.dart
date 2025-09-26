import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_config.dart';
import 'core/api_client.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme/pixpal_theme.dart';

void main() {
  const config = AppConfig.development;
  final dio = Dio(BaseOptions(
    baseUrl: config.baseUrl,
    connectTimeout: Duration(seconds: config.connectTimeout),
    receiveTimeout: Duration(seconds: config.receiveTimeout),
  ));
  final apiClient = ApiClient(dio);
  runApp(ProviderScope(overrides: [
    apiClientProvider.overrideWithValue(apiClient),
  ], child: const PixPalApp()));
}

class PixPalApp extends ConsumerWidget {
  const PixPalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'PixPal',
      theme: PixPalTheme.lightTheme,
      home: authState.isAuthenticated ? const HomeScreen() : const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}



