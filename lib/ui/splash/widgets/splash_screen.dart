import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/auth/widgets/brand_mark.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/loading_indicator.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/state_message.dart';
import 'package:flutter_test_api/ui/splash/view_models/splash_view_model.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) =>
          SplashViewModel(context.read(), context.read())..start.execute(),
      builder: (context, _) {
        final start = context.read<SplashViewModel>().start;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const BrandMark(),
                    ListenableBuilder(
                      listenable: start,
                      builder: (context, _) => switch (start.failure) {
                        null => const LoadingIndicator(),
                        final failure => Column(
                          children: [
                            StateMessage.retry(
                              message: failure.message,
                              onRetry: start.execute,
                            ),
                            TextButton(
                              onPressed: context
                                  .read<SessionViewModel>()
                                  .logout
                                  .execute,
                              child: const Text('Đăng xuất'),
                            ),
                          ],
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
