import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/ui/core/widgets/organization_choices.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('a divider separates the stores and none follows the last', (
    tester,
  ) async {
    await tester.pumpApp(
      backendWithMe(
        memberships: [
          membershipJson(),
          membershipJson(
            organization: organizationJson(id: 'org-3', name: 'Kho phụ'),
          ),
        ],
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tài khoản'),
      ),
    );
    await tester.pumpAndSettle();
    Finder inChoices(Finder finder) =>
        find.descendant(of: find.byType(OrganizationChoices), matching: finder);
    final divider = inChoices(find.byType(Divider));
    expect(divider, findsOneWidget);
    final line = tester.getCenter(divider).dy;
    expect(
      line,
      greaterThan(
        tester.getCenter(inChoices(find.text('Điện máy Minh Phát'))).dy,
      ),
    );
    expect(
      line,
      lessThan(tester.getCenter(inChoices(find.text('Kho phụ'))).dy),
    );
  });
}
