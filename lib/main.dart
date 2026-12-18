import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/common_strings.dart';
import 'package:flutter_test_api/core/di/feature_repository_providers.dart';
import 'package:flutter_test_api/core/router/app_router.dart';
import 'package:flutter_test_api/core/theme/app_theme.dart';
import 'package:flutter_test_api/core/theme/theme_viewmodel.dart';
import 'package:flutter_test_api/features/auth/repositories/auth_repository.dart';
import 'package:flutter_test_api/features/auth/services/auth_service.dart';
import 'package:flutter_test_api/features/auth/viewmodels/forgot_password_viewmodel.dart';
import 'package:flutter_test_api/features/auth/viewmodels/login_viewmodel.dart';
import 'package:flutter_test_api/features/auth/viewmodels/register_viewmodel.dart';
import 'package:flutter_test_api/features/home/viewmodels/home_viewmodel.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  final AuthService? authService;
  final GoRouter? router;
  final ThemeMode themeMode;

  const MyApp({
    super.key,
    this.authService,
    this.router,
    this.themeMode = ThemeMode.system,
  });

  @override
  Widget build(BuildContext context) {
    final service = authService ?? AuthService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeViewModel>(
          create: (_) => ThemeViewModel(initialMode: themeMode),
        ),
        Provider<AuthRepository>(
          create: (_) => AuthRepository(authService: service),
        ),
        ...buildFeatureRepositoryProviders(),
        Provider<GoRouter>(
          create: (_) => router ?? AppRouter.createRouter(),
          dispose: (_, appRouter) {
            if (router == null) {
              appRouter.dispose();
            }
          },
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) =>
              HomeViewModel(authRepository: context.read<AuthRepository>())
                ..loadSession(),
        ),
        ChangeNotifierProvider<LoginViewModel>(
          create: (context) => LoginViewModel(
            authRepository: context.read<AuthRepository>(),
            onLoginSuccess: context.read<HomeViewModel>().setSession,
          ),
        ),
        ChangeNotifierProvider<RegisterViewModel>(
          create: (context) => RegisterViewModel(
            authRepository: context.read<AuthRepository>(),
            onRegisterSuccess: context.read<LoginViewModel>().prefillPhone,
          ),
        ),
        ChangeNotifierProvider<ForgotPasswordViewModel>(
          create: (context) => ForgotPasswordViewModel(
            authRepository: context.read<AuthRepository>(),
            onResetSuccess: context.read<LoginViewModel>().prefillPhone,
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          final activeThemeMode = context.watch<ThemeViewModel>().themeMode;
          return MaterialApp.router(
            title: CommonStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: activeThemeMode,
            routerConfig: context.read<GoRouter>(),
          );
        },
      ),
    );
  }
}
