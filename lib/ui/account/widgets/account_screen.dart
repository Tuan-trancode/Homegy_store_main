import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/theme_preference.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';
import 'package:flutter_test_api/ui/core/themes/theme_view_model.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/choice_row.dart';
import 'package:flutter_test_api/ui/core/widgets/hero_card.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/logout_button.dart';
import 'package:flutter_test_api/ui/core/widgets/organization_choices.dart';
import 'package:flutter_test_api/ui/core/widgets/section_title.dart';
import 'package:flutter_test_api/ui/core/widgets/tab_app_bar.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final account = session.profile?.account;
    if (account == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: TabAppBar(title: 'Tài khoản'),
      body: ListView(
        padding: const .only(top: 8, bottom: 24),
        children: [
          Padding(
            padding: const .symmetric(horizontal: 20),
            child: _AccountSummary(account),
          ),
          const SectionTitle('Cửa hàng'),
          AppCard(
            margin: const .symmetric(horizontal: 20),
            padding: .zero,
            child: OrganizationChoices(
              onSelected: () => context.go(Routes.home),
            ),
          ),
          const SectionTitle('Quản lý'),
          CardGroup(
            margin: const .symmetric(horizontal: 20),
            children: [
              if (session.can(.roleView))
                ListRow(
                  leading: const _RowIcon(Icons.shield_outlined),
                  title: 'Vai trò',
                  onTap: () => context.go(Routes.roles),
                ),
              ListRow(
                leading: const _RowIcon(Icons.mail_outline),
                title: 'Lời mời của tôi',
                onTap: () => context.push(Routes.invitations),
              ),
              ListRow(
                leading: const _RowIcon(Icons.description_outlined),
                title: 'Hồ sơ của tôi',
                onTap: () => context.push(Routes.applications),
              ),
            ],
          ),
          const SectionTitle('Giao diện'),
          const _ThemeChoices(),
          const LogoutButton(),
        ],
      ),
    );
  }
}

class _AccountSummary extends StatelessWidget {
  const _AccountSummary(this.account);

  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<BrandColors>()!;
    return HeroCard(
      children: [
        Row(
          spacing: 14,
          children: [
            Avatar(account.fullName, size: 56),
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                spacing: 4,
                children: [
                  Text(
                    account.fullName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: brand.onHero,
                      fontSize: 22,
                    ),
                  ),
                  Text(
                    Formatters.phone(account.phone),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: brand.onHeroMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RowIcon extends StatelessWidget {
  const _RowIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant);
}

class _ThemeChoices extends StatelessWidget {
  const _ThemeChoices();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ThemeViewModel>();
    return CardGroup(
      margin: const .symmetric(horizontal: 20),
      children: [
        for (final theme in ThemePreference.values)
          ChoiceRow(
            title: switch (theme) {
              .system => 'Theo điện thoại',
              .light => 'Sáng',
              .dark => 'Tối',
            },
            selected: theme == viewModel.theme,
            onTap: () => viewModel.select(theme),
          ),
      ],
    );
  }
}
