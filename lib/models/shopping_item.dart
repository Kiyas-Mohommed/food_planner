class ShoppingItem {
  final String id;
  final String name;
  final String unit; // measurement text, e.g. "150 g"
  final double? amount; // price in Rs. (null for items from a recipe)
  final bool checked;
  final DateTime createdAt;
  final bool pending; // true while waiting to sync

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.amount,
    required this.checked,
    required this.createdAt,
    required this.pending,
  });
}