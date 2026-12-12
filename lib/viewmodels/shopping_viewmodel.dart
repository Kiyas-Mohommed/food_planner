import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/shopping_list.dart';
import '../repositories/shopping_repository.dart';
import '../utils/messages.dart';

class ShoppingViewModel extends ChangeNotifier {
  final ShoppingRepository _repository;
  StreamSubscription<List<ShoppingList>>? _listSubscription;
  final Map<String, StreamSubscription<ItemCounts>> _countSubscriptions = {};
  final Map<String, ItemCounts> _counts = {};

  List<ShoppingList> _lists = [];
  bool _loading = true;
  String? _error;

  List<ShoppingList> get lists => _lists;
  bool get loading => _loading;
  String? get error => _error;

  ItemCounts countsFor(String listId) => _counts[listId] ?? const ItemCounts();

  ShoppingViewModel(this._repository) {
    _listSubscription = _repository.watchLists().listen(
      _onLists,
      onError: (_) {
        _loading = false;
        _error = Messages.shoppingLoadError;
        notifyListeners();
      },
    );
  }

  void _onLists(List<ShoppingList> lists) {
    _lists = lists;
    _loading = false;
    _error = null;
    final ids = lists.map((list) => list.id).toSet();

    // Stop watching lists that no longer exist.
    for (final id in _countSubscriptions.keys.toList()) {
      if (!ids.contains(id)) {
        _countSubscriptions.remove(id)?.cancel();
        _counts.remove(id);
      }
    }

    // Start watching the items of new lists (for the progress bar).
    for (final id in ids) {
      _countSubscriptions.putIfAbsent(
        id,
            () => _repository.watchCounts(id).listen(
              (counts) {
            _counts[id] = counts;
            notifyListeners();
          },
          onError: (_) {},
        ),
      );
    }
    notifyListeners();
  }

  // The three methods below are not awaited: offline, they finish only
  // after syncing, but the screen updates at once from the local copy.
  void createList({
    required String name,
    required String description,
    required void Function(String message) onError,
  }) {
    _repository
        .createList(name: name, description: description)
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  void updateList({
    required String listId,
    required String name,
    required String description,
    required void Function(String message) onError,
  }) {
    _repository
        .updateList(listId: listId, name: name, description: description)
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  void deleteList(String listId, void Function(String message) onError) {
    _repository
        .deleteList(listId)
        .catchError((Object _) => onError(Messages.firestoreError));
  }

  @override
  void dispose() {
    _listSubscription?.cancel();
    for (final subscription in _countSubscriptions.values) {
      subscription.cancel();
    }
    super.dispose();
  }
}