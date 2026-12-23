final class Category {
  const Category({
    required this.id,
    required this.parentId,
    required this.name,
  });

  final String id;
  final String? parentId;
  final String name;
}
