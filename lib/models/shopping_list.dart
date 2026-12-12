class ShoppingList {
  final String id;
  final String name;
  final String description; // empty when not set
  final DateTime createdAt;
  final String sourceRecipeKey; // empty for a custom list
  final bool pending; // true while waiting to sync

  const ShoppingList({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.sourceRecipeKey,
    required this.pending,
  });
}

class ItemCounts {
  final int total;
  final int checked;
  const ItemCounts({this.total = 0, this.checked = 0});
}