import 'package:flutter/material.dart';

import '../models/shopping_item.dart';
import '../utils/amount_format.dart';

class ItemTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  // Example: "150 g | Rs. 100". Empty parts are left out.
  String get _subtitle {
    final parts = <String>[];
    if (item.unit.isNotEmpty) parts.add(item.unit);
    if (item.amount != null) parts.add('Rs. ${formatAmount(item.amount!)}');
    return parts.join(' | ');
  }

  @override
  Widget build(BuildContext context) {
    final checked = item.checked;
    final iconColor = checked ? Colors.grey : Colors.black87;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: checked ? 'Mark as pending' : 'Mark as done',
            icon: Icon(
              checked ? Icons.check_circle : Icons.radio_button_unchecked,
              color: checked ? const Color(0xFF1F2937) : Colors.grey,
              size: 28,
            ),
            onPressed: onToggle,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: checked ? Colors.grey : Colors.black87,
                    decoration: checked ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (_subtitle.isNotEmpty)
                  Text(
                    _subtitle,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                  ),
              ],
            ),
          ),
          if (item.pending)
            const Tooltip(
              message: 'Waiting to sync',
              child: Icon(Icons.sync, size: 18),
            ),
          // Edit and delete stay enabled even for checked items.
          IconButton(
            tooltip: 'Edit item',
            icon: Icon(Icons.edit_outlined, color: iconColor),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Delete item',
            icon: Icon(Icons.delete_outline, color: iconColor),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}