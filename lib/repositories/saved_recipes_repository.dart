import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/recipe.dart';

class SavedStatus {
  final bool isSaved;
  final bool pending; // true while the change is waiting to sync
  const SavedStatus({required this.isSaved, required this.pending});
}

class SavedRecipesRepository {
  // users/{uid}/savedRecipes/{recipeKey}
  CollectionReference<Map<String, dynamic>> get _collection {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('savedRecipes');
  }

  // Live status of one recipe. Also fires for changes made offline.
  Stream<SavedStatus> status(String recipeKey) {
    return _collection
        .doc(recipeKey)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) => SavedStatus(
      isSaved: snapshot.exists,
      pending: snapshot.metadata.hasPendingWrites,
    ));
  }

  // All saved recipes, newest first. Works offline from the local copy.
  Stream<List<Recipe>> watchAll() {
    return _collection
        .orderBy('savedAt', descending: true)
        .snapshots(includeMetadataChanges: true)
        .map((snapshot) =>
        snapshot.docs.map((doc) => Recipe.fromMap(doc.data())).toList());
  }

  // Do not await these in the UI: offline they finish only after syncing.
  Future<void> save(Recipe recipe) {
    return _collection.doc(recipe.key).set({
      ...recipe.toMap(),
      'savedAt': Timestamp.now(),
    });
  }

  Future<void> unsave(String recipeKey) {
    return _collection.doc(recipeKey).delete();
  }
}