import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/invitation.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/applications/widgets/detail_line.dart';
import 'package:flutter_test_api/ui/core/widgets/app_card.dart';
import 'package:flutter_test_api/ui/core/widgets/async_list_view.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/ui/core/widgets/leading_box.dart';
import 'package:flutter_test_api/ui/core/widgets/org_type_label.dart';
import 'package:flutter_test_api/ui/invitations/view_models/invitations_view_model.dart';
import 'package:flutter_test_api/utils/formatters.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class InvitationsScreen extends StatelessWidget {
  const InvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) =>
        InvitationsViewModel(context.read(), context.read())..load.execute(),
    child: const _Invitations(),
  );
}

class _Invitations extends StatelessWidget {
  const _Invitations();

  Future<void> _accept(BuildContext context, Invitation invitation) async {
    final accept = context.read<InvitationsViewModel>().accept;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final result = await accept.execute(invitation);
    if (result == null) return;
    _announce(messenger, switch (result) {
      Ok() => 'Đã chấp nhận lời mời của ${invitation.organization.name}.',
      Error(:final failure) => failure.message,
    });
    if (result is Ok) router.go(Routes.home);
  }

  Future<void> _decline(BuildContext context, Invitation invitation) async {
    final decline = context.read<InvitationsViewModel>().decline;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await confirmDialog(
      context,
      title: 'Từ chối lời mời?',
      message: 'Bạn sẽ không tham gia ${invitation.organization.name}.',
      confirmLabel: 'Từ chối',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final result = await decline.execute(invitation.id);
    if (result == null) return;
    _announce(messenger, switch (result) {
      Ok() => 'Đã từ chối lời mời của ${invitation.organization.name}.',
      Error(:final failure) => failure.message,
    });
  }

  void _announce(ScaffoldMessengerState messenger, String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<InvitationsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Lời mời của tôi')),
      body: ListenableBuilder(
        listenable: .merge([viewModel.accept, viewModel.decline]),
        builder: (_, _) {
          final busy = viewModel.accept.running || viewModel.decline.running;
          return Column(
            children: [
              if (busy)
                const LinearProgressIndicator(semanticsLabel: 'Đang xử lý'),
              Expanded(
                child: AsyncListView(
                  command: viewModel.load,
                  grouped: false,
                  emptyMessage:
                      'Chưa có lời mời nào. Nhờ người quản lý cửa hàng mời '
                      'bạn bằng số điện thoại này.',
                  itemBuilder: (_, invitation) {
                    final locked = busy || viewModel.load.running;
                    return _InvitationRow(
                      invitation: invitation,
                      onAccept: locked
                          ? null
                          : () => _accept(context, invitation),
                      onDecline: locked
                          ? null
                          : () => _decline(context, invitation),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InvitationRow extends StatelessWidget {
  const _InvitationRow({
    required this.invitation,
    required this.onAccept,
    required this.onDecline,
  });

  final Invitation invitation;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      margin: const .symmetric(horizontal: 20, vertical: 6),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              const IconBox(Icons.storefront_outlined),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 4,
                  children: [
                    Text(
                      invitation.organization.name,
                      style: theme.textTheme.headlineSmall,
                    ),
                    Text(
                      invitation.organization.type.label,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Column(
            spacing: 8,
            children: [
              DetailLine(
                icon: Icons.shield_outlined,
                text:
                    'Vai trò: '
                    '${invitation.roles.map((role) => role.name).join(', ')}',
              ),
              DetailLine(
                icon: Icons.schedule,
                text:
                    'Hết hạn lúc '
                    '${Formatters.dateTime(invitation.expiresAt)}',
              ),
            ],
          ),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: onAccept,
                child: const Text('Chấp nhận'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: onDecline,
                child: const Text('Từ chối'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
