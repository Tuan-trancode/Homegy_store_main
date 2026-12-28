import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/domain/models/organization.dart';
import 'package:flutter_test_api/domain/models/workspace.dart';

void main() {
  const workspace = Workspace(
    organization: Organization(
      id: 'o',
      type: .dealer,
      code: 'DL01',
      name: 'Cửa hàng Hoa Sen',
      parentOrgId: null,
      status: .active,
    ),
    roles: [],
    permissions: {'member.view', 'member.invite'},
  );

  test('permissions follow the profile', () {
    expect(workspace.can(.memberView), isTrue);
    expect(workspace.can(.roleManage), isFalse);
    expect(workspace.canInviteMembers, isFalse);
  });

  test('only owned permissions can be granted', () {
    expect(workspace.canGrant(['member.view']), isTrue);
    expect(workspace.canGrant(['member.view', 'order.view']), isFalse);
  });

  test('capability bound permissions are left to the server', () {
    expect(
      workspace.canGrant([
        'member.view',
        'member.disable',
        'partner.approve',
        'partner.suspend',
      ]),
      isTrue,
    );
  });
}
