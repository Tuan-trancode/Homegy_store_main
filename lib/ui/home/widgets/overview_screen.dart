import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/app_sheet.dart';
import 'package:flutter_test_api/ui/core/widgets/count_badge.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/hero_card.dart';
import 'package:flutter_test_api/ui/core/widgets/list_row.dart';
import 'package:flutter_test_api/ui/core/widgets/message_banner.dart';
import 'package:flutter_test_api/ui/core/widgets/org_type_label.dart';
import 'package:flutter_test_api/ui/core/widgets/organization_choices.dart';
import 'package:flutter_test_api/ui/core/widgets/section_title.dart';
import 'package:flutter_test_api/ui/core/widgets/shortcut_tile.dart';
import 'package:flutter_test_api/ui/core/widgets/status_chip.dart';
import 'package:flutter_test_api/ui/home/view_models/overview_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionViewModel>();
    final workspace = session.workspace;
    if (workspace == null) return const SizedBox.shrink();
    final organization = workspace.organization;
    final reviewsApplications =
        organization.type == .distributor && workspace.can(.partnerApprove);
    return ChangeNotifierProvider(
      key: ValueKey((organization.id, reviewsApplications)),
      create: (context) => OverviewViewModel(
        context.read(),
        context.read(),
        orgId: organization.id,
        reviewsApplications: reviewsApplications,
      )..refresh(),
      child: _OverviewView(
        workspace: workspace,
        canSwitch: session.profile!.workspaces.length > 1,
      ),
    );
  }
}

class _OverviewView extends StatefulWidget {
  const _OverviewView({required this.workspace, required this.canSwitch});

  final Workspace workspace;
  final bool canSwitch;

  @override
  State<_OverviewView> createState() => _OverviewViewState();
}

class _OverviewViewState extends State<_OverviewView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onShow: () => context.read<OverviewViewModel>().refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final load = context.read<SessionViewModel>().load;
    await Future.wait([
      load.execute(),
      context.read<OverviewViewModel>().refresh(),
    ]);
    if (!mounted) return;
    if (load.failure case final failure?) showMessage(context, failure.message);
  }

  @override
  Widget build(BuildContext context) {
    final workspace = widget.workspace;
    final notice = switch (workspace.organization.status) {
      .active => null,
      .suspended => 'Cửa hàng đang tạm ngưng, chỉ xem được.',
      .terminated => 'Cửa hàng đã chấm dứt hợp tác, chỉ xem được.',
    };
    return AnnotatedRegion(
      value: Theme.of(context).brightness == .dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const .only(top: 16, bottom: 24),
              children: [
                if (notice != null)
                  MessageBanner(message: notice, tone: .warning),
                Padding(
                  padding: const .symmetric(horizontal: 20),
                  child: _OrganizationSummary(
                    workspace: workspace,
                    canSwitch: widget.canSwitch,
                  ),
                ),
                const _PendingTasks(),
                const SectionTitle('Lối tắt'),
                Padding(
                  padding: const .symmetric(horizontal: 20),
                  child: _Shortcuts(workspace: workspace),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrganizationSummary extends StatelessWidget {
  const _OrganizationSummary({
    required this.workspace,
    required this.canSwitch,
  });

  final Workspace workspace;
  final bool canSwitch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = theme.extension<BrandColors>()!;
    final muted = theme.textTheme.bodySmall?.copyWith(color: brand.onHeroMuted);
    final organization = workspace.organization;
    return HeroCard(
      children: [
        Column(
          crossAxisAlignment: .start,
          mainAxisSize: .min,
          spacing: 4,
          children: [
            Wrap(
              spacing: 12,
              children: [
                Text(organization.type.label, style: muted),
                Text(organization.code, style: muted),
              ],
            ),
            Semantics(
              header: true,
              child: Text(
                organization.name,
                maxLines: 3,
                overflow: .ellipsis,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: brand.onHero,
                ),
              ),
            ),
          ],
        ),
        StatusChip.organization(organization.status),
        Divider(color: brand.heroLine),
        Row(
          mainAxisAlignment: .spaceBetween,
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  Text('Vai trò của tôi', style: muted),
                  Text(
                    workspace.roles.map((role) => role.name).join(', '),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: brand.onHero,
                    ),
                  ),
                ],
              ),
            ),
            if (canSwitch)
              Flexible(
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: brand.heroAccent,
                  ),
                  onPressed: () => showAppSheet<void>(
                    context,
                    title: 'Đổi cửa hàng',
                    builder: (context) => SingleChildScrollView(
                      child: OrganizationChoices(
                        onSelected: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  child: const Text('Đổi cửa hàng'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _PendingTasks extends StatelessWidget {
  const _PendingTasks();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<OverviewViewModel>();
    return ListenableBuilder(
      listenable: Listenable.merge([viewModel.invitations, viewModel.pending]),
      builder: (context, _) {
        final applications = viewModel.pending.items.length;
        final invitations = viewModel.invitations.value?.length ?? 0;
        if (applications == 0 && invitations == 0) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: .stretch,
          children: [
            const SectionTitle('Cần xử lý'),
            CardGroup(
              margin: const .symmetric(horizontal: 20),
              children: [
                if (applications > 0)
                  ListRow(
                    leading: CountBadge(
                      '$applications${viewModel.pending.hasMore ? '+' : ''}',
                    ),
                    title: 'Hồ sơ đại lý chờ duyệt',
                    onTap: () => context.go(Routes.dealers),
                  ),
                if (invitations > 0)
                  ListRow(
                    leading: CountBadge('$invitations'),
                    title: 'Lời mời đang chờ bạn',
                    onTap: () => context.push(Routes.invitations),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts({required this.workspace});

  final Workspace workspace;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      if (workspace.canInviteMembers)
        ShortcutTile(
          icon: Icons.person_add_alt,
          label: 'Mời nhân viên',
          onTap: () => context.push(Routes.inviteMember),
        ),
      if (workspace.can(.roleView))
        ShortcutTile(
          icon: Icons.shield_outlined,
          label: 'Vai trò',
          onTap: () => context.go(Routes.roles),
        ),
      ShortcutTile(
        icon: Icons.mail_outline,
        label: 'Lời mời của tôi',
        onTap: () => context.push(Routes.invitations),
      ),
      ShortcutTile(
        icon: Icons.description_outlined,
        label: 'Hồ sơ của tôi',
        onTap: () => context.push(Routes.applications),
      ),
    ];
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        for (var start = 0; start < tiles.length; start += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: .stretch,
              spacing: 12,
              children: [
                Expanded(child: tiles[start]),
                Expanded(
                  child: start + 1 < tiles.length
                      ? tiles[start + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
