final class Paged<T> {
  const Paged({required this.items, required this.nextCursor});

  final List<T> items;
  final String? nextCursor;
}
