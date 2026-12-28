import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:provider/provider.dart';

class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key});

  Future<void> _logout(BuildContext context) async {
    final logout = context.read<SessionViewModel>().logout;
    final confirmed = await confirmDialog(
      context,
      title: 'Đăng xuất?',
      message: 'Lần sau cần nhập lại số điện thoại và mật khẩu.',
      confirmLabel: 'Đăng xuất',
      destructive: true,
    );
    if (confirmed) await logout.execute();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .fromLTRB(20, 24, 20, 0),
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      onPressed: () => _logout(context),
      child: const Text('Đăng xuất'),
    ),
  );
}
