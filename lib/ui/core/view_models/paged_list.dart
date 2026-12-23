import 'package:flutter/foundation.dart';
import 'package:flutter_test_api/domain/models/app_failure.dart';
import 'package:flutter_test_api/domain/models/paged.dart';
import 'package:flutter_test_api/utils/result.dart';

class PagedList<T> extends ChangeNotifier {
  PagedList(this._fetch);

  final Future<Result<Paged<T>>> Function(String? cursor) _fetch;

  List<T> _items = const [];
  String? _cursor;
  AppFailure? _error;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  int _generation = 0;
  late Future<void> Function() _lastRequest = refresh;

  List<T> get items => _items;

  bool get isLoading => _isLoading;

  AppFailure? get error => _error;

  bool get hasMore => _cursor != null;

  Future<void> refresh() {
    _lastRequest = refresh;
    _isLoading = true;
    _isLoadingMore = false;
    return _load(null, const []);
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;
    _lastRequest = loadMore;
    _isLoadingMore = true;
    await _load(_cursor, _items);
  }

  Future<void> retry() => _lastRequest();

  Future<void> _load(String? cursor, List<T> previous) async {
    final generation = ++_generation;
    _error = null;
    notifyListeners();
    final result = await _fetch(cursor);
    if (generation != _generation) return;
    _isLoading = false;
    _isLoadingMore = false;
    switch (result) {
      case Ok(:final value):
        _items = [...previous, ...value.items];
        _cursor = value.nextCursor;
      case Error(:final failure):
        _error = failure;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }
}
