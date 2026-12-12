import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/shopping_list.dart';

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