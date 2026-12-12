import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shopping_list.dart';
import '../utils/messages.dart';
import '../viewmodels/shopping_viewmodel.dart';
import '../widgets/popups.dart';
import '../widgets/shopping_list_card.dart';
import 'items_view.dart';

class ShoppingView extends StatelessWidget {
  const ShoppingView({super.key});

  Future<void> _create(BuildContext context) async {
    final vm = context.read<ShoppingViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showListDialog(context);
    if (result == null) return;
    vm.createList(
      name: result.name,
      description: result.description,
      onError: (message) =>
          messenger.showSnackBar(SnackBar(content: Text(message))),
    );
    messenger.showSnackBar(const SnackBar(content: Text(Messages.listCreated)));
  }

  Future<void> _edit(BuildContext context, ShoppingList list) async {
    final vm = context.read<ShoppingViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final result = await showListDialog(context, existing: list);
    if (result == null) return;
    vm.updateList(
      listId: list.id,
      name: result.name,
      description: result.description,
      onError: (message) =>
          messenger.showSnackBar(SnackBar(content: Text(message))),
    );
    messenger.showSnackBar(const SnackBar(content: Text(Messages.listUpdated)));
  }

  Future<void> _delete(BuildContext context, ShoppingList list) async {
    final vm = context.read<ShoppingViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed =
    await showConfirmDelete(context, 'Delete this list and its items?');
    if (!confirmed) return;
    vm.deleteList(
      list.id,
          (message) => messenger.showSnackBar(SnackBar(content: Text(message))),
    );
    messenger.showSnackBar(const SnackBar(content: Text(Messages.listDeleted)));
  }

  Widget _body(BuildContext context, ShoppingViewModel vm) {
    if (vm.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.error != null) {
      return Center(child: Text(vm.error!));
    }
    if (vm.lists.isEmpty) {
      return const Center(
        child: Text(Messages.noShoppingLists, textAlign: TextAlign.center),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: vm.lists.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final list = vm.lists[index];
        return ShoppingListCard(
          list: list,
          counts: vm.countsFor(list.id),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ItemsView(listId: list.id, listName: list.name),
            ),
          ),
          onEdit: () => _edit(context, list),
          onDelete: () => _delete(context, list),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShoppingViewModel>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        backgroundColor: const Color(0xFF1F2937),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Create List'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Shopping Lists',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Expanded(child: _body(context, vm)),
            ],
          ),
        ),
      ),
    );
  }
}