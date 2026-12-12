import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shopping_item.dart';
import '../repositories/shopping_repository.dart';
import '../utils/messages.dart';
import '../utils/validators.dart';
import '../viewmodels/items_viewmodel.dart';
import '../widgets/item_tile.dart';
import '../widgets/popups.dart';

class ItemsView extends StatelessWidget {
  final String listId;
  final String listName;

  const ItemsView({super.key, required this.listId, required this.listName});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ItemsViewModel(ShoppingRepository(), listId),
      child: _ItemsPage(listName: listName),
    );
  }
}

class _ItemsPage extends StatefulWidget {
  final String listName;
  const _ItemsPage({required this.listName});

  @override
  State<_ItemsPage> createState() => _ItemsPageState();
}

class _ItemsPageState extends State<_ItemsPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _unit = TextEditingController();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _amount.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint) => InputDecoration(
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
  );

  void _showMessage(ScaffoldMessengerState messenger, String text) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  void _add() {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<ItemsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    vm.addItem(
      name: _name.text.trim(),
      unit: _unit.text.trim(),
      amount: double.parse(_amount.text.trim()),
      onError: (message) => _showMessage(messenger, message),
    );
    _name.clear();
    _unit.clear();
    _amount.clear();
    _formKey.currentState!.reset();
    _showMessage(messenger, Messages.itemAdded);
  }

  Future<void> _edit(ShoppingItem item) async {
    final vm = context.read<ItemsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showItemDialog(context, existing: item);
    if (result == null) return;
    vm.updateItem(
      itemId: item.id,
      name: result.name,
      unit: result.unit,
      amount: result.amount,
      onError: (message) => _showMessage(messenger, message),
    );
    _showMessage(messenger, Messages.itemUpdated);
  }

  Future<void> _delete(ShoppingItem item) async {
    final vm = context.read<ItemsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showConfirmDelete(context, 'Delete this item?');
    if (!confirmed) return;
    vm.deleteItem(item, (message) => _showMessage(messenger, message));
    _showMessage(messenger, Messages.itemDeleted);
  }

  void _toggle(ShoppingItem item) {
    final vm = context.read<ItemsViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    vm.toggleChecked(item, (message) => _showMessage(messenger, message));
  }

  List<Widget> _itemWidgets(ItemsViewModel vm) {
    if (vm.loading) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (vm.error != null) {
      return [Center(child: Text(vm.error!))];
    }
    if (vm.items.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(
            child: Text(Messages.noItems, textAlign: TextAlign.center),
          ),
        ),
      ];
    }
    return [
      for (final item in vm.items)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ItemTile(
            item: item,
            onToggle: () => _toggle(item),
            onEdit: () => _edit(item),
            onDelete: () => _delete(item),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemsViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.listName), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _CountsCard(total: vm.total, pending: vm.pending, done: vm.done),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _name,
                        decoration: _decoration('Add an item, e.g. Lemons'),
                        validator: Validators.itemName,
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: _add,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(96, 56),
                      ),
                      child: const Text('+ Add'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _unit,
                        decoration: _decoration('Unit, e.g. 150 g'),
                        validator: Validators.itemUnit,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _amount,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: _decoration('Amount (Rs.), e.g. 150'),
                        validator: Validators.itemAmount,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._itemWidgets(vm),
        ],
      ),
    );
  }
}

class _CountsCard extends StatelessWidget {
  final int total;
  final int pending;
  final int done;

  const _CountsCard({
    required this.total,
    required this.pending,
    required this.done,
  });

  Widget _stat(String label, int value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final divider = Container(width: 1, height: 40, color: Colors.grey.shade300);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _stat('TOTAL', total),
          divider,
          _stat('PENDING', pending),
          divider,
          _stat('DONE', done),
        ],
      ),
    );
  }
}