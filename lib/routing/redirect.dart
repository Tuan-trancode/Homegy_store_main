import 'package:flutter_test_api/domain/models/session_status.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';
import 'package:flutter_test_api/routing/routes.dart';

const _publicRoutes = {
  Routes.login,
  Routes.register,
  Routes.registerCode,
  Routes.registerDetails,
  Routes.forgotPassword,
  Routes.forgotPasswordCode,
  Routes.forgotPasswordDetails,
  Routes.activate,
  Routes.activateDetails,
};
const _entryRoutes = {..._publicRoutes, Routes.splash, Routes.welcome};

String? redirectFor(
  String location, {
  required SessionStatus status,
  Profile? profile,
  Workspace? workspace,
}) {
  final target = switch (status) {
    .unknown => Routes.splash,
    .signedOut => _publicRoutes.contains(location) ? location : Routes.login,
    .signedIn when profile == null => Routes.splash,
    .signedIn when workspace == null =>
      _allowsWithoutWorkspace(location) ? location : Routes.welcome,
    .signedIn => _allows(workspace!, location) ? location : Routes.home,
  };
  return target == location ? null : target;
}

bool _allowsWithoutWorkspace(String location) =>
    location == Routes.welcome ||
    location == Routes.invitations ||
    location.startsWith(Routes.applications);

bool _allows(Workspace workspace, String location) {
  if (_entryRoutes.contains(location)) return false;
  return switch (location) {
    Routes.inviteMember => workspace.canInviteMembers,
    Routes.newRole => workspace.can(.roleView) && workspace.can(.roleManage),
    _ when location.startsWith(Routes.products) => workspace.can(.catalogView),
    _ when location.startsWith(Routes.members) => workspace.can(.memberView),
    _ when location.startsWith(Routes.dealers) =>
      workspace.organization.type == .distributor,
    _ when location.startsWith(Routes.roles) => workspace.can(.roleView),
    _ => true,
  };
}
