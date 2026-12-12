import 'package:flutter/material.dart';

import '../models/shopping_list.dart';
import '../models/shopping_item.dart';
import '../utils/amount_format.dart';
import '../utils/validators.dart';

class ListFormResult {
  final String name;
  final String description;
  const ListFormResult({required this.name, required this.description});
}

// Create (existing == null) or edit a list. Returns null if cancelled.
Future<ListFormResult?> showListDialog(
    BuildContext context, {
      ShoppingList? existing,
    }) {
  return showDialog<ListFormResult>(
    context: context,
    builder: (_) => _ListDialog(existing: existing),
  );
}

// Returns true only if the user confirms.
Future<bool> showConfirmDelete(BuildContext context, String message) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete'),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete', style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _ListDialog extends StatefulWidget {
  final ShoppingList? existing;
  const _ListDialog({this.existing});

  @override
  State<_ListDialog> createState() => _ListDialogState();
}

class _ListDialogState extends State<_ListDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
  TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _description =
  TextEditingController(text: widget.existing?.description ?? '');

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ListFormResult(
        name: _name.text.trim(),
        description: _description.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Create list' : 'Edit list'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'List name',
                border: OutlineInputBorder(),
              ),
              validator: Validators.listName,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _description,
              maxLength: 100,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                border: OutlineInputBorder(),
              ),
              validator: Validators.listDescription,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class ItemFormResult {
  final String name;
  final String unit;
  final double amount;
  const ItemFormResult({
    required this.name,
    required this.unit,
    required this.amount,
  });
}

// Edit an item. Returns null if cancelled.
Future<ItemFormResult?> showItemDialog(
    BuildContext context, {
      required ShoppingItem existing,
    }) {
  return showDialog<ItemFormResult>(
    context: context,
    builder: (_) => _ItemDialog(existing: existing),
  );
}

class _ItemDialog extends StatefulWidget {
  final ShoppingItem existing;
  const _ItemDialog({required this.existing});

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
  TextEditingController(text: widget.existing.name);
  late final TextEditingController _unit =
  TextEditingController(text: widget.existing.unit);
  late final TextEditingController _amount = TextEditingController(
    text: widget.existing.amount == null
        ? ''
        : formatAmount(widget.existing.amount!),
  );

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ItemFormResult(
        name: _name.text.trim(),
        unit: _unit.text.trim(),
        amount: double.parse(_amount.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit item'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Item name',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.itemName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _unit,
                decoration: const InputDecoration(
                  labelText: 'Unit, e.g. 150 g',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.itemUnit,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amount,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount (Rs.)',
                  border: OutlineInputBorder(),
                ),
                validator: Validators.itemAmount,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}