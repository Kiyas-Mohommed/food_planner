import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/shopping_item.dart';
import '../repositories/shopping_repository.dart';
import '../utils/messages.dart';

class ItemsViewModel extends ChangeNotifier {
  final ShoppingRepository _repository;
  final String listId;
  StreamSubscription<List<ShoppingItem>>? _subscription;

  List<ShoppingItem> _items = [];
  bool _loading = true;
  String? _error;

  List<ShoppingItem> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  int get total => _items.length;
  int get done => _items.where((item) => item.checked).length;
  int get pending => total - done;

  ItemsViewModel(this._repository, this.listId) {
    _subscription = _repository.watchItems(listId).listen(
          (items) {
        _items = items;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        _error = Messages.itemsLoadError;
        notifyListeners();
      },
    );
  }

  // None of these are awaited: the screen updates from the local copy.
  void addItem({
    required String name,
    required String unit,
    required double amount,
    required void Function(String message) onError,
  }) {
    _repository
        .addItem(listId: listId, name: name, unit: unit, amount: amount)
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  void updateItem({
    required String itemId,
    required String name,
    required String unit,
    required double amount,
    required void Function(String message) onError,
  }) {
    _repository
        .updateItem(
      listId: listId,
      itemId: itemId,
      name: name,
      unit: unit,
      amount: amount,
    )
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  void toggleChecked(
      ShoppingItem item,
      void Function(String message) onError,
      ) {
    _repository
        .setChecked(listId, item.id, !item.checked)
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  void deleteItem(
      ShoppingItem item,
      void Function(String message) onError,
      ) {
    _repository
        .deleteItem(listId, item.id)
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}