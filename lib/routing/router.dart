import 'package:flutter/material.dart';
import 'package:flutter_test_api/domain/models/otp_ticket.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/routing/redirect.dart';
import 'package:flutter_test_api/routing/routes.dart';
import 'package:flutter_test_api/ui/account/widgets/account_screen.dart';
import 'package:flutter_test_api/ui/applications/widgets/application_form_screen.dart';
import 'package:flutter_test_api/ui/applications/widgets/applications_screen.dart';
import 'package:flutter_test_api/ui/auth/view_models/account_details_view_model.dart';
import 'package:flutter_test_api/ui/auth/widgets/account_details_screen.dart';
import 'package:flutter_test_api/ui/auth/widgets/activation_code_screen.dart';
import 'package:flutter_test_api/ui/auth/widgets/login_screen.dart';
import 'package:flutter_test_api/ui/auth/widgets/otp_screen.dart';
import 'package:flutter_test_api/ui/auth/widgets/request_otp_screen.dart';
import 'package:flutter_test_api/ui/catalog/widgets/product_detail_screen.dart';
import 'package:flutter_test_api/ui/catalog/widgets/products_screen.dart';
import 'package:flutter_test_api/ui/core/view_models/session_view_model.dart';
import 'package:flutter_test_api/ui/dealers/widgets/dealer_detail_screen.dart';
import 'package:flutter_test_api/ui/dealers/widgets/dealers_screen.dart';
import 'package:flutter_test_api/ui/home/widgets/home_shell.dart';
import 'package:flutter_test_api/ui/home/widgets/overview_screen.dart';
import 'package:flutter_test_api/ui/invitations/widgets/invitations_screen.dart';
import 'package:flutter_test_api/ui/members/widgets/invite_member_screen.dart';
import 'package:flutter_test_api/ui/members/widgets/members_screen.dart';
import 'package:flutter_test_api/ui/roles/widgets/role_form_screen.dart';
import 'package:flutter_test_api/ui/roles/widgets/roles_screen.dart';
import 'package:flutter_test_api/ui/splash/widgets/splash_screen.dart';
import 'package:flutter_test_api/ui/welcome/widgets/welcome_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

GoRouter createRouter(
  SessionViewModel session,
  GlobalKey<NavigatorState> rootKey,
) {
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.splash,
    refreshListenable: session,
    redirect: (_, state) => redirectFor(
      state.uri.path,
      status: session.status,
      profile: session.profile,
      workspace: session.workspace,
    ),
    onException: (_, _, router) => router.go(Routes.home),
    routes: [
      _route(Routes.splash, (_) => const SplashScreen()),
      _route(
        Routes.login,
        (state) => LoginScreen(initialPhone: _phoneOf(state)),
      ),
      _route(
        Routes.register,
        (state) => RequestOtpScreen(
          title: 'Đăng ký tài khoản',
          codeRoute: Routes.registerCode,
          initialPhone: _phoneOf(state),
        ),
      ),
      _otpRoute(Routes.registerCode, Routes.registerDetails),
      _detailsRoute(Routes.registerDetails, .register),
      _route(
        Routes.forgotPassword,
        (state) => RequestOtpScreen(
          title: 'Quên mật khẩu',
          codeRoute: Routes.forgotPasswordCode,
          initialPhone: _phoneOf(state),
        ),
      ),
      _otpRoute(Routes.forgotPasswordCode, Routes.forgotPasswordDetails),
      _detailsRoute(Routes.forgotPasswordDetails, .resetPassword),
      _route(
        Routes.activate,
        (state) => ActivationCodeScreen(initialPhone: _phoneOf(state)),
      ),
      _detailsRoute(Routes.activateDetails, .activate),
      _route(Routes.welcome, (_) => const WelcomeScreen()),
      _route(
        Routes.applications,
        (_) => const ApplicationsScreen(),
        routes: [_route('new', (_) => const ApplicationFormScreen())],
      ),
      _route(Routes.invitations, (_) => const InvitationsScreen()),
      StatefulShellRoute.indexedStack(
        pageBuilder: (_, state, shell) => MaterialPage(
          key: state.pageKey,
          child: HomeShell(shell: shell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [_route(Routes.home, (_) => const OverviewScreen())],
          ),
          StatefulShellBranch(
            routes: [
              _organizationRoute(
                Routes.products,
                (orgId, _) => ProductsScreen(orgId: orgId),
                routes: [
                  _organizationRoute(
                    ':productId',
                    (orgId, state) => ProductDetailScreen(
                      orgId: orgId,
                      productId: state.pathParameters['productId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _organizationRoute(
                Routes.members,
                (orgId, _) => MembersScreen(orgId: orgId),
                routes: [
                  _organizationRoute(
                    'invite',
                    (orgId, _) => InviteMemberScreen(orgId: orgId),
                    navigatorKey: rootKey,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _organizationRoute(
                Routes.dealers,
                (orgId, _) => DealersScreen(orgId: orgId),
                routes: [
                  _organizationRoute(
                    ':dealerId',
                    (orgId, state) => DealerDetailScreen(
                      orgId: orgId,
                      dealerId: state.pathParameters['dealerId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _route(
                Routes.account,
                (_) => const AccountScreen(),
                routes: [
                  _organizationRoute(
                    'roles',
                    (orgId, _) => RolesScreen(orgId: orgId),
                    routes: [
                      _organizationRoute(
                        'new',
                        (orgId, _) => RoleFormScreen(orgId: orgId),
                        navigatorKey: rootKey,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

String? _phoneOf(GoRouterState state) => switch (state.extra) {
  final String phone => phone,
  _ => null,
};

GoRoute _route(
  String path,
  Widget Function(GoRouterState state) build, {
  GlobalKey<NavigatorState>? navigatorKey,
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  parentNavigatorKey: navigatorKey,
  routes: routes,
  pageBuilder: (_, state) =>
      MaterialPage(key: state.pageKey, child: build(state)),
);

GoRoute _otpRoute(String path, String detailsRoute) => _route(
  path,
  (state) => switch (state.extra) {
    final OtpTicket ticket => OtpScreen(
      ticket: ticket,
      detailsRoute: detailsRoute,
    ),
    _ => const _BackToLogin(),
  },
);

GoRoute _detailsRoute(String path, AccountPurpose purpose) => _route(
  path,
  (state) => switch (state.extra) {
    final VerifiedCode verified => AccountDetailsScreen(
      purpose: purpose,
      verified: verified,
    ),
    _ => const _BackToLogin(),
  },
);

GoRoute _organizationRoute(
  String path,
  Widget Function(String orgId, GoRouterState state) build, {
  GlobalKey<NavigatorState>? navigatorKey,
  List<RouteBase> routes = const [],
}) => _route(
  path,
  (state) => _OrganizationScope(builder: (orgId) => build(orgId, state)),
  navigatorKey: navigatorKey,
  routes: routes,
);

class _BackToLogin extends StatefulWidget {
  const _BackToLogin();

  @override
  State<_BackToLogin> createState() => _BackToLoginState();
}

class _BackToLoginState extends State<_BackToLogin> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(Routes.login);
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

class _OrganizationScope extends StatelessWidget {
  const _OrganizationScope({required this.builder});

  final Widget Function(String orgId) builder;

  @override
  Widget build(BuildContext context) {
    final orgId = context.select<SessionViewModel, String?>(
      (session) => session.workspace?.organization.id,
    );
    return orgId == null
        ? const SizedBox.shrink()
        : KeyedSubtree(key: ValueKey(orgId), child: builder(orgId));
  }
}
