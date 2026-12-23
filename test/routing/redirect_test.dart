import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/domain/models/account.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/routing/redirect.dart';
import 'package:flutter_test_api/routing/routes.dart';

const _profile = Profile(
  account: Account(id: 'a', phone: '', fullName: '', status: .active),
  workspaces: [],
  hasBrandMembership: false,
);

Workspace _workspace(OrgType type, Set<AppPermission> permissions) => Workspace(
  organization: Organization(
    id: 'o',
    type: type,
    code: 'O',
    name: 'O',
    parentOrgId: null,
    status: .active,
  ),
  roles: const [],
  permissions: {for (final permission in permissions) permission.code},
);

void main() {
  test('waits on the splash screen until the session is known', () {
    expect(redirectFor(Routes.home, status: .unknown), Routes.splash);
    expect(redirectFor(Routes.splash, status: .unknown), isNull);
  });

  test('signed out users only see public screens', () {
    for (final route in [
      Routes.login,
      Routes.register,
      Routes.forgotPassword,
      Routes.registerCode,
      Routes.registerDetails,
      Routes.forgotPasswordCode,
      Routes.forgotPasswordDetails,
      Routes.activate,
      Routes.activateDetails,
    ]) {
      expect(redirectFor(route, status: .signedOut), isNull);
    }
    expect(redirectFor(Routes.home, status: .signedOut), Routes.login);
    expect(redirectFor(Routes.splash, status: .signedOut), Routes.login);
  });

  test('signed in users wait for their profile', () {
    expect(redirectFor(Routes.login, status: .signedIn), Routes.splash);
  });

  test('users without an organization stay in the onboarding screens', () {
    String? redirect(String location) =>
        redirectFor(location, status: .signedIn, profile: _profile);
    for (final route in [
      Routes.welcome,
      Routes.applications,
      Routes.newApplication,
      Routes.invitations,
    ]) {
      expect(redirect(route), isNull);
    }
    for (final route in [Routes.splash, Routes.home, Routes.members]) {
      expect(redirect(route), Routes.welcome);
    }
  });

  group('with an organization', () {
    String? redirect(
      String location, {
      OrgType type = .dealer,
      Set<AppPermission> permissions = const {},
    }) => redirectFor(
      location,
      status: .signedIn,
      profile: _profile,
      workspace: _workspace(type, permissions),
    );

    test('entry screens lead home', () {
      for (final route in [
        Routes.splash,
        Routes.login,
        Routes.registerDetails,
        Routes.welcome,
      ]) {
        expect(redirect(route), Routes.home);
      }
      for (final route in [
        Routes.home,
        Routes.account,
        Routes.invitations,
        Routes.newApplication,
      ]) {
        expect(redirect(route), isNull);
      }
    });

    test('members need their permissions', () {
      expect(redirect(Routes.members), Routes.home);
      expect(redirect(Routes.members, permissions: {.memberView}), isNull);
      expect(
        redirect(Routes.inviteMember, permissions: {.memberView}),
        Routes.home,
      );
      expect(
        redirect(
          Routes.inviteMember,
          permissions: {.memberInvite, .memberManageRoles, .roleView},
        ),
        isNull,
      );
    });

    test('products need their permission', () {
      expect(redirect(Routes.products), Routes.home);
      expect(redirect(Routes.product('p')), Routes.home);
      expect(
        redirect(Routes.product('p'), permissions: {.catalogView}),
        isNull,
      );
    });

    test('dealers are for distributors', () {
      expect(redirect(Routes.dealer('d')), Routes.home);
      expect(redirect(Routes.dealer('d'), type: .distributor), isNull);
    });

    test('roles need their permissions', () {
      expect(redirect(Routes.roles), Routes.home);
      expect(redirect(Routes.roles, permissions: {.roleView}), isNull);
      expect(redirect(Routes.newRole, permissions: {.roleView}), Routes.home);
      expect(
        redirect(Routes.newRole, permissions: {.roleView, .roleManage}),
        isNull,
      );
    });
  });
}
