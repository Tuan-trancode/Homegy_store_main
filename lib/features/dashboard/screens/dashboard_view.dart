import 'package:flutter/material.dart';
import 'package:flutter_test_api/core/constants/app_routes.dart';
import 'package:flutter_test_api/core/constants/common_strings.dart';
import 'package:flutter_test_api/core/theme/theme_viewmodel.dart';
import 'package:flutter_test_api/core/widgets/app_dialog.dart';
import 'package:flutter_test_api/core/widgets/app_info_bottom_sheet.dart';
import 'package:flutter_test_api/core/widgets/app_placeholder_banner.dart';
import 'package:flutter_test_api/core/widgets/app_section_title.dart';
import 'package:flutter_test_api/core/widgets/async_body/app_async_body.dart';
import 'package:flutter_test_api/features/auth/viewmodels/login_viewmodel.dart';
import 'package:flutter_test_api/features/dashboard/constants/dashboard_strings.dart';
import 'package:flutter_test_api/features/dashboard/models/dashboard_summary_model.dart';
import 'package:flutter_test_api/features/dashboard/models/dealer_utility.dart';
import 'package:flutter_test_api/features/dashboard/viewmodels/dashboard_viewmodel.dart';
import 'package:flutter_test_api/features/dashboard/widgets/business_overview_section.dart';
import 'package:flutter_test_api/features/dashboard/widgets/logout_button.dart';
import 'package:flutter_test_api/features/dashboard/widgets/theme_mode_tile.dart';
import 'package:flutter_test_api/features/dashboard/widgets/utility_menu/dealer_utility_menu.dart';
import 'package:flutter_test_api/features/home/constants/home_strings.dart';
import 'package:flutter_test_api/features/home/viewmodels/home_viewmodel.dart';
import 'package:flutter_test_api/features/home/widgets/home_status_header.dart';
import 'package:flutter_test_api/features/home/widgets/session_card/home_session_card.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

/// UI của màn hình — chỉ đọc state từ ViewModel đã được cung cấp bởi Screen.
class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final session = context.watch<HomeViewModel>();
    final themeVm = context.watch<ThemeViewModel>();
    final summary = vm.summary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(DashboardStrings.title),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: vm.loadSummary,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AppPlaceholderBanner(message: DashboardStrings.placeholder),
            const SizedBox(height: 12),
            HomeStatusHeader(phoneText: session.displayPhone),
            const SizedBox(height: 16),
            AppAsyncBody(
              isLoading: vm.isLoading,
              errorMessage: vm.errorMessage,
              isEmpty: summary == null,
              onRetry: vm.loadSummary,
              builder: (_) => BusinessOverviewSection(
                summary: summary!,
                onInventoryTap: () => _showInventory(context, summary),
              ),
            ),
            const SizedBox(height: 16),
            ThemeModeTile(
              isDark: themeVm.isDarkEffective(context),
              onChanged: themeVm.toggleDarkMode,
            ),
            const SizedBox(height: 16),
            DealerUtilityMenu(
              onSelected: (item) => _showUtility(context, item),
            ),
            const SizedBox(height: 16),
            const AppSectionTitle(DashboardStrings.accountTitle),
            HomeSessionCard(
              statusText: session.sessionStatusText,
              hasToken: session.hasToken,
              maskedToken: session.maskedAccessToken,
            ),
            const SizedBox(height: 16),
            LogoutButton(onPressed: () => _confirmLogout(context)),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showInventory(BuildContext context, DashboardSummaryModel summary) {
    final lines = summary.inventory
        .map((item) => '• ${item.productName}: ${item.quantity} cái')
        .join('\n');

    showAppInfoBottomSheet(
      context: context,
      title: '${DashboardStrings.inventoryTitle} (${summary.inventoryCount})',
      description: '$lines\n\n${CommonStrings.detailsPendingApi}',
      icon: Icons.warehouse_outlined,
    );
  }

  void _showUtility(BuildContext context, DealerUtility item) {
    showAppInfoBottomSheet(
      context: context,
      title: item.title,
      description: '${item.subtitle}\n\n${CommonStrings.detailsPendingApi}',
      icon: item.icon,
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: HomeStrings.logoutDialogTitle,
      message: HomeStrings.logoutDialogContent,
      confirmText: HomeStrings.logoutButton,
      isDestructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    await context.read<HomeViewModel>().logout();
    if (!context.mounted) return;

    context.read<LoginViewModel>().resetAfterLogout();
    context.go(AppRoutes.login);
  }
}
