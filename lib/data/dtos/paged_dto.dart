import 'package:flutter_test_api/data/dtos/json.dart';
import 'package:flutter_test_api/domain/models/paged.dart';

extension type PagedDto(Json json) {
  Paged<T> toEntity<T>(T Function(Json item) decode) => Paged(
    items: json.readList('items', decode),
    nextCursor: json['nextCursor'] as String?,
  );
}
