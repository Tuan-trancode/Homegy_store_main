import 'package:flutter/widgets.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/verified_code.dart';
import 'package:flutter_test_api/ui/core/view_models/command.dart';
import 'package:flutter_test_api/utils/result.dart';
import 'package:go_router/go_router.dart';

mixin CodeEntry<T extends StatefulWidget> on State<T> {
  final formKey = GlobalKey<FormState>();
  final code = TextEditingController();

  Command<VerifiedCode> get check;

  String get detailsRoute;

  Future<Result<VerifiedCode>?> runCheck();

  Future<void> submitCode() async {
    if (!formKey.currentState!.validate()) return;
    final result = await runCheck();
    if (!mounted) return;
    switch (result) {
      case Ok(value: final verified) when ModalRoute.of(context)!.isCurrent:
        final failure = await context.push<AppFailure>(
          detailsRoute,
          extra: verified,
        );
        if (!mounted || failure == null) return;
        code.clear();
        check.fail(failure);
      case Error(:final failure) when failure.rejectsCode:
        code.clear();
      default:
    }
  }

  void forgetFailure() {
    if (check.failure != null) check.clear();
  }

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }
}
