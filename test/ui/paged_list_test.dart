import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/ui/core/themes/app_theme.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';
import 'package:flutter_test_api/ui/core/widgets/paged_list_view.dart';
import 'package:flutter_test_api/utils/result.dart';

typedef _Page = Result<Paged<int>>;

_Page _page(List<int> items, [String? nextCursor]) =>
    .ok(Paged(items: items, nextCursor: nextCursor));

const _Page _failure = .error(AppFailure(.network, 'Mất mạng'));

void main() {
  test('appends pages until the cursor ends', () async {
    final cursors = <String?>[];
    final list = PagedList((cursor) async {
      cursors.add(cursor);
      return cursor == null ? _page([1, 2], 'next') : _page([3]);
    });
    await list.refresh();
    expect(list.hasMore, isTrue);
    await list.loadMore();
    expect(list.items, [1, 2, 3]);
    expect(list.hasMore, isFalse);
    await list.loadMore();
    expect(cursors, [null, 'next']);
  });

  test('a refresh drops the page still loading', () async {
    final more = Completer<_Page>();
    final list = PagedList(
      (cursor) => cursor == null ? .value(_page([1], 'next')) : more.future,
    );
    await list.refresh();
    final pending = list.loadMore();
    await list.refresh();
    more.complete(_page([99]));
    await pending;
    expect(list.items, [1]);
  });

  test('a failed page keeps the items and can be retried', () async {
    var online = false;
    final list = PagedList<int>(
      (cursor) async => switch (cursor) {
        null => _page([1], 'next'),
        _ => online ? _page([2]) : _failure,
      },
    );
    await list.refresh();
    await list.loadMore();
    expect(list.items, [1]);
    expect(list.error?.message, 'Mất mạng');
    online = true;
    await list.retry();
    expect(list.items, [1, 2]);
    expect(list.error, isNull);
  });

  test('stays silent once disposed', () async {
    final gate = Completer<_Page>();
    final list = PagedList((_) => gate.future);
    final pending = list.refresh();
    list.dispose();
    gate.complete(_page([1]));
    await pending;
  });

  group('PagedListView', () {
    Future<void> pumpList(WidgetTester tester, PagedList<int> list) async {
      addTearDown(list.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: PagedListView(
              list: list,
              emptyMessage: 'Chưa có gì',
              itemBuilder: (_, item) =>
                  SizedBox(height: 64, child: Text('Số $item')),
            ),
          ),
        ),
      );
      unawaited(list.refresh());
      await tester.pumpAndSettle();
    }

    testWidgets('fills a short screen with further pages', (tester) async {
      final list = PagedList(
        (cursor) async => cursor == null ? _page([1], 'next') : _page([2]),
      );
      await pumpList(tester, list);
      expect(find.text('Số 1'), findsOneWidget);
      expect(find.text('Số 2'), findsOneWidget);
    });

    testWidgets('shows a retry row after a failed page', (tester) async {
      var online = false;
      final list = PagedList<int>(
        (cursor) async => switch (cursor) {
          null => _page([1], 'next'),
          _ => online ? _page([2]) : _failure,
        },
      );
      await pumpList(tester, list);
      expect(find.text('Số 1'), findsOneWidget);
      expect(find.text('Mất mạng'), findsOneWidget);
      online = true;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(find.text('Số 2'), findsOneWidget);
    });

    testWidgets('explains an empty list', (tester) async {
      await pumpList(tester, PagedList((_) async => _page([])));
      expect(find.text('Chưa có gì'), findsOneWidget);
    });
  });
}
