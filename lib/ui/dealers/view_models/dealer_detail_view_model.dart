import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/repositories/dealer_repository.dart';
import 'package:flutter_test_api/domain/repositories/member_repository.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';

class DealerDetailViewModel extends ChangeNotifier {
  DealerDetailViewModel(
    this._dealers,
    this._members, {
    required this._orgId,
    required this._dealerId,
  }) {
    _changes = _dealers.changes.listen((_) => load.reload());
  }

  final DealerRepository _dealers;
  final MemberRepository _members;
  final String _orgId;
  final String _dealerId;
  late final StreamSubscription<void> _changes;

  late final load = Command0(() => _dealers.get(_dealerId));
  late final members = PagedList(
    (cursor) => _members.list(_dealerId, cursor: cursor),
  );
  late final suspend = Command1<void, String>(
    (reason) => _dealers.suspend(_orgId, _dealerId, reason),
  );
  late final resume = Command0(() => _dealers.resume(_orgId, _dealerId));

  @override
  void dispose() {
    unawaited(_changes.cancel());
    load.dispose();
    members.dispose();
    suspend.dispose();
    resume.dispose();
    super.dispose();
  }
}
