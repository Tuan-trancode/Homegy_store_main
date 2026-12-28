import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/partner_application.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/applications/view_models/applications_view_model.dart';
import 'package:flutter_test_api/ui/applications/widgets/application_card.dart';
import 'package:flutter_test_api/ui/core/widgets/async_list_view.dart';
import 'package:flutter_test_api/ui/core/widgets/dialogs.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ApplicationsScreen extends StatelessWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
    create: (context) => ApplicationsViewModel(context.read())..load.execute(),
    child: const _Applications(),
  );
}

class _Applications extends StatelessWidget {
  const _Applications();

  Future<void> _cancel(
    BuildContext context,
    PartnerApplication application,
  ) async {
    final cancel = context.read<ApplicationsViewModel>().cancel;
    final confirmed = await confirmDialog(
      context,
      title: 'Hủy hồ sơ?',
      message: 'Hồ sơ "${application.name}" sẽ không được duyệt nữa.',
      confirmLabel: 'Hủy hồ sơ',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final result = await cancel.execute(application.id);
    if (result == null || !context.mounted) return;
    showMessage(context, switch (result) {
      Ok() => 'Đã hủy hồ sơ.',
      Error(:final failure) => failure.message,
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<ApplicationsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ của tôi')),
      body: AsyncListView(
        command: viewModel.load,
        grouped: false,
        emptyMessage:
            'Chưa có hồ sơ nào. Nộp hồ sơ để trở thành đại lý hoặc '
            'nhà phân phối.',
        itemBuilder: (_, application) => ApplicationCard(
          application: application,
          action: application.status == .pending
              ? ListenableBuilder(
                  listenable: viewModel.cancel,
                  builder: (_, _) => TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    onPressed:
                        viewModel.cancel.running || viewModel.load.running
                        ? null
                        : () => _cancel(context, application),
                    child: const Text('Hủy hồ sơ'),
                  ),
                )
              : null,
        ),
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: viewModel.load,
        builder: (_, _) => switch (viewModel.load.value) {
          final applications? when !applications.hasPending => SafeArea(
            minimum: const .fromLTRB(20, 12, 20, 12),
            child: FilledButton(
              onPressed: () => context.push(Routes.newApplication),
              child: const Text('Nộp hồ sơ'),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}
