import 'package:flutter/material.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/async_list_view.dart';
import 'package:flutter_test_api/ui/roles/view_models/roles_view_model.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RolesScreen extends StatelessWidget {
  const RolesScreen({super.key, required this.orgId});

  final String orgId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => RolesViewModel(context.read(), orgId)..load.execute(),
    child: const _RoleList(),
  );
}

class _RoleList extends StatelessWidget {
  const _RoleList();

  @override
  Widget build(BuildContext context) {
    final canManage = context.watch<SessionViewModel>().can(.roleManage);
    return Scaffold(
      appBar: AppBar(title: const Text('Vai trò')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              heroTag: null,
              onPressed: () => context.push(Routes.newRole),
              label: const Text('Tạo vai trò'),
            )
          : null,
      body: AsyncListView<RoleSummary>(
        command: context.read<RolesViewModel>().load,
        itemBuilder: (context, summary) =>
            _RoleTile(key: ValueKey(summary.role.id), summary: summary),
        emptyMessage: 'Chưa có vai trò nào.',
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({super.key, required this.summary});

  final RoleSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExpansionTile(
      title: Text(summary.role.name, style: theme.textTheme.titleSmall),
      subtitle: Text(
        summary.role.isSystem ? 'Vai trò mặc định' : 'Vai trò tùy chỉnh',
        style: theme.textTheme.bodySmall,
      ),
      iconColor: theme.colorScheme.secondary,
      collapsedIconColor: theme.colorScheme.onSurfaceVariant,
      shape: const Border(),
      collapsedShape: const Border(),
      minTileHeight: 64,
      tilePadding: const .symmetric(horizontal: 16),
      childrenPadding: const .fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: .stretch,
      children: [
        for (final permission in summary.permissions)
          Padding(
            padding: const .symmetric(vertical: 4),
            child: Text(permission),
          ),
      ],
    );
  }
}
