import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/member.dart';
import 'package:flutter_test_api/domain/repositories/member_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';

class MembersViewModel extends ChangeNotifier {
  MembersViewModel(this._members, this.orgId) {
    _changes = _members.changes.listen((_) => members.refresh());
  }

  final MemberRepository _members;
  final String orgId;
  late final StreamSubscription<void> _changes;

  late final members = PagedList<Member>(
    (cursor) => _members.list(orgId, cursor: cursor),
  );

  @override
  void dispose() {
    unawaited(_changes.cancel());
    members.dispose();
    super.dispose();
  }
}
