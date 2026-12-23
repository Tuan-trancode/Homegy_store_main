import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test_api/routing/router.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';
import 'package:flutter_test_api/ui/core/themes/theme_view_model.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

class App extends StatefulWidget {
  const App({super.key, required this.providers});

  final List<SingleChildWidget> providers;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () =>
          _navigatorKey.currentContext?.read<SessionViewModel>().refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ...widget.providers,
      Provider<GoRouter>(
        create: (context) => createRouter(context.read(), _navigatorKey),
        dispose: (_, router) => router.dispose(),
      ),
    ],
    builder: (context, _) => MaterialApp.router(
      title: 'Homegy Store',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (context.watch<ThemeViewModel>().theme) {
        .system => .system,
        .light => .light,
        .dark => .dark,
      },
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: context.read<GoRouter>(),
    ),
  );
}
