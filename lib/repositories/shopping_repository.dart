import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/shopping_list.dart';
import '../models/recipe.dart';
import '../models/shopping_item.dart';

class ShoppingRepository {
  // users/{uid}/shoppingLists/{listId}
  CollectionReference<Map<String, dynamic>> get _lists {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('shoppingLists');
  }

  // READ: all lists, newest first. Works offline.
  Stream<List<ShoppingList>> watchLists() {
    return _lists
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => snapshot.docs.map(_toList).toList());
  }

  // READ: how many items a list has, and how many are checked.
  Stream<ItemCounts> watchCounts(String listId) {
    return _lists.doc(listId).collection('items').snapshots().map((snapshot) {
      final checked =
          snapshot.docs.where((doc) => doc.data()['checked'] == true).length;
      return ItemCounts(total: snapshot.size, checked: checked);
    });
  }

  // CREATE. Do not await this in the UI.
  Future<void> createList({
    required String name,
    required String description,
  }) {
    final data = <String, dynamic>{
      'name': name,
      'createdAt': Timestamp.now(),
    };
    if (description.isNotEmpty) data['description'] = description;
    return _lists.doc().set(data);
  }

  // UPDATE: changes only the edited fields.
  Future<void> updateList({
    required String listId,
    required String name,
    required String description,
  }) {
    return _lists.doc(listId).update({
      'name': name,
      'description': description.isEmpty ? FieldValue.delete() : description,
    });
  }

  // DELETE: Firestore does not delete sub-collections, so the items are
  // deleted first, then the list, in one batch (limit: 500 operations).
  Future<void> deleteList(String listId) async {
    final listRef = _lists.doc(listId);
    final items = await listRef.collection('items').get();
    final batch = FirebaseFirestore.instance.batch();
    for (final item in items.docs) {
      batch.delete(item.reference);
    }
    batch.delete(listRef);
    await batch.commit();
  }

  CollectionReference<Map<String, dynamic>> _items(String listId) =>
      _lists.doc(listId).collection('items');

  // READ: items of one list, newest first. Works offline.
  Stream<List<ShoppingItem>> watchItems(String listId) {
    return _items(listId)
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => snapshot.docs.map((doc) {
      final data = doc.data();
      final created = data['createdAt'];
      return ShoppingItem(
        id: doc.id,
        name: (data['name'] ?? '').toString(),
        unit: (data['unit'] ?? '').toString(),
        amount: (data['amount'] as num?)?.toDouble(),
        checked: data['checked'] == true,
        createdAt:
        created is Timestamp ? created.toDate() : DateTime.now(),
        pending: doc.metadata.hasPendingWrites,
      );
    }).toList());
  }

  // CREATE
  Future<void> addItem({
    required String listId,
    required String name,
    required String unit,
    required double amount,
  }) {
    return _items(listId).doc().set({
      'name': name,
      'unit': unit,
      'amount': amount,
      'checked': false,
      'createdAt': Timestamp.now(),
    });
  }

  // UPDATE
  Future<void> updateItem({
    required String listId,
    required String itemId,
    required String name,
    required String unit,
    required double amount,
  }) {
    return _items(listId).doc(itemId).update({
      'name': name,
      'unit': unit,
      'amount': amount,
    });
  }

  Future<void> setChecked(String listId, String itemId, bool checked) {
    return _items(listId).doc(itemId).update({'checked': checked});
  }

  // DELETE
  Future<void> deleteItem(String listId, String itemId) {
    return _items(listId).doc(itemId).delete();
  }

  // Finds a list that was already made from this recipe (uses local data,
  // so it also works offline).
  Future<ShoppingList?> findListForRecipe(String recipeKey) async {
    final snapshot = await _lists
        .where('sourceRecipeKey', isEqualTo: recipeKey)
        .limit(1)
        .get(const GetOptions(source: Source.cache));
    if (snapshot.docs.isEmpty) return null;
    return _toList(snapshot.docs.first);
  }

  // Creates a list and one item per ingredient in ONE batch write.
  // Not awaited: offline, it is stored locally and syncs later.
  ShoppingList addRecipeAsList(Recipe recipe, void Function() onError) {
    final name =
    recipe.name.length > 40 ? recipe.name.substring(0, 40) : recipe.name;
    final listRef = _lists.doc();
    final batch = FirebaseFirestore.instance.batch();
    final now = DateTime.now().millisecondsSinceEpoch;

    batch.set(listRef, {
      'name': name,
      'createdAt': Timestamp.fromMillisecondsSinceEpoch(now),
      'sourceRecipeKey': recipe.key,
    });

    // Items show newest first, so each ingredient gets a slightly earlier
    // time. This keeps the recipe's order on screen.
    for (var i = 0; i < recipe.ingredients.length; i++) {
      final ingredient = recipe.ingredients[i];
      batch.set(listRef.collection('items').doc(), {
        'name': ingredient.name,
        'unit': ingredient.measure,
        'amount': null,
        'checked': false,
        'createdAt': Timestamp.fromMillisecondsSinceEpoch(now - i - 1),
      });
    }

    batch.commit().catchError((Object _) {
      onError();
    });

    return ShoppingList(
      id: listRef.id,
      name: name,
      description: '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(now),
      sourceRecipeKey: recipe.key,
      pending: true,
    );
  }

  ShoppingList _toList(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final created = data['createdAt'];
    return ShoppingList(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
      sourceRecipeKey: (data['sourceRecipeKey'] ?? '').toString(),
      pending: doc.metadata.hasPendingWrites,
    );
  }
}