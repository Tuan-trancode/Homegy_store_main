import 'package:flutter/material.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/applications/view_models/applications_view_model.dart';
import 'package:flutter_test_api/ui/applications/widgets/application_card.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/async_content.dart';
import 'package:flutter_test_api/ui/core/widgets/count_badge.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/logout_button.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/night_theme.dart';
import 'package:flutter_test_api/ui/core/widgets/section_title.dart';
import 'package:flutter_test_api/ui/welcome/view_models/welcome_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => NightTheme(
    child: ChangeNotifierProvider(
      create: (context) =>
          WelcomeViewModel(context.read(), context.read())..refresh(),
      child: const _Welcome(),
    ),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  Future<void> _refresh(BuildContext context) async {
    final load = context.read<SessionViewModel>().load;
    await Future.wait([
      load.execute(),
      context.read<WelcomeViewModel>().refresh(),
    ]);
    if (!context.mounted) return;
    if (load.failure case final failure?) showMessage(context, failure.message);
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<SessionViewModel>().profile;
    if (profile == null) return const SizedBox.shrink();
    final viewModel = context.read<WelcomeViewModel>();
    return Scaffold(
      body: Column(
        crossAxisAlignment: .stretch,
        children: [
          _Greeting(name: profile.account.fullName),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const .only(bottom: 24),
                children: [
                  if (profile.hasBrandMembership)
                    const MessageBanner(
                      message:
                          'Tài khoản nhân viên Hãng vui lòng dùng web quản trị.',
                      tone: .warning,
                    ),
                  AsyncContent(
                    command: viewModel.invitations,
                    onRetry: viewModel.invitations.execute,
                    builder: (_, invitations) => CardGroup(
                      margin: const .symmetric(horizontal: 20),
                      children: [
                        ListRow(
                          title: 'Lời mời',
                          subtitle: invitations.isEmpty
                              ? 'Chưa có lời mời nào'
                              : '${invitations.length} lời mời đang chờ bạn',
                          leading: invitations.isEmpty
                              ? null
                              : CountBadge('${invitations.length}'),
                          onTap: () => context.push(Routes.invitations),
                        ),
                      ],
                    ),
                  ),
                  const SectionTitle('Hồ sơ đối tác'),
                  AsyncContent(
                    command: viewModel.applications,
                    onRetry: viewModel.applications.execute,
                    builder: (_, applications) => Column(
                      crossAxisAlignment: .stretch,
                      spacing: 12,
                      children: [
                        if (applications.firstOrNull case final latest?) ...[
                          ApplicationCard(application: latest),
                          if (!applications.hasPending)
                            const Padding(
                              padding: .symmetric(horizontal: 20),
                              child: _SubmitApplicationButton(),
                            ),
                          CardGroup(
                            margin: const .symmetric(horizontal: 20),
                            children: [
                              ListRow(
                                title: 'Hồ sơ của tôi',
                                onTap: () => context.push(Routes.applications),
                              ),
                            ],
                          ),
                        ] else
                          AppCard(
                            margin: const .symmetric(horizontal: 20),
                            padding: const .all(20),
                            child: Column(
                              crossAxisAlignment: .start,
                              spacing: 16,
                              children: [
                                const IconBox(Icons.description_outlined),
                                const Text(
                                  'Nộp hồ sơ để trở thành đại lý hoặc '
                                  'nhà phân phối của Homegy.',
                                ),
                                if (!applications.hasPending)
                                  const _SubmitApplicationButton(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const LogoutButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const .fromLTRB(20, 24, 20, 16),
        child: Column(
          crossAxisAlignment: .start,
          spacing: 6,
          children: [
            Text('Homegy Store', style: textTheme.titleMedium),
            Semantics(
              header: true,
              child: Text(
                'Chào $name',
                maxLines: 3,
                overflow: .ellipsis,
                style: textTheme.headlineLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmitApplicationButton extends StatelessWidget {
  const _SubmitApplicationButton();

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () => context.push(Routes.newApplication),
    child: const Text('Nộp hồ sơ'),
  );
}
