import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_api/ui/core/view_models/paged_list.dart';
import 'package:flutter_test_api/ui/core/widgets/loading_indicator.dart';
import 'package:flutter_test_api/ui/core/widgets/state_message.dart';

class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.list,
    required this.itemBuilder,
    required this.emptyMessage,
    this.header,
    this.onRefresh,
    this.grouped = true,
  });

  final PagedList<T> list;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final Widget? header;
  final RefreshCallback? onRefresh;
  final bool grouped;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: onRefresh ?? list.refresh,
    child: ListenableBuilder(
      listenable: list,
      builder: (context, _) => CustomScrollView(
        keyboardDismissBehavior: .onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: header),
          if (grouped && header == null)
            const SliverPadding(padding: .only(top: 8)),
          SliverList.builder(
            itemCount: list.items.length,
            itemBuilder: (context, index) {
              final item = itemBuilder(context, list.items[index]);
              if (!grouped) return item;
              return _GroupedItem(
                first: index == 0,
                last: index == list.items.length - 1,
                child: item,
              );
            },
          ),
          SliverList.list(children: [?_footer()]),
          const SliverPadding(padding: .only(bottom: 96)),
        ],
      ),
    ),
  );

  Widget? _footer() {
    if (list.error case final error?) {
      return StateMessage.retry(message: error.message, onRetry: list.retry);
    }
    if (list.hasMore && !list.isLoading) {
      return _LoadMoreTrigger(key: ObjectKey(list.items), list: list);
    }
    if (list.items.isNotEmpty) return null;
    return list.isLoading
        ? const LoadingIndicator()
        : StateMessage(message: emptyMessage);
  }
}

class _GroupedItem extends StatelessWidget {
  const _GroupedItem({
    required this.first,
    required this.last,
    required this.child,
  });

  final bool first;
  final bool last;
  final Widget child;

  BorderRadius _corners(double radius) => .vertical(
    top: first ? .circular(radius) : .zero,
    bottom: last ? .circular(radius) : .zero,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const .symmetric(horizontal: 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.outlineVariant,
          borderRadius: _corners(16),
        ),
        child: Padding(
          padding: .fromLTRB(1, first ? 1 : 0, 1, 1),
          child: Material(
            color: colors.surface,
            borderRadius: _corners(15),
            clipBehavior: .antiAlias,
            child: child,
          ),
        ),
      ),
    );
  }
}

class _LoadMoreTrigger extends StatefulWidget {
  const _LoadMoreTrigger({super.key, required this.list});

  final PagedList<Object?> list;

  @override
  State<_LoadMoreTrigger> createState() => _LoadMoreTriggerState();
}

class _LoadMoreTriggerState extends State<_LoadMoreTrigger> {
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      if (mounted) unawaited(widget.list.loadMore());
    });
  }

  @override
  Widget build(BuildContext context) => const LoadingIndicator();
}
