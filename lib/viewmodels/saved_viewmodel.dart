import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../repositories/saved_recipes_repository.dart';
import '../utils/messages.dart';

class SavedViewModel extends ChangeNotifier {
  final SavedRecipesRepository _repository;
  StreamSubscription<List<Recipe>>? _subscription;

  List<Recipe> _recipes = [];
  bool _loading = true;
  String? _error;

  List<Recipe> get recipes => _recipes;
  bool get loading => _loading;
  String? get error => _error;

  SavedViewModel(this._repository) {
    _subscription = _repository.watchAll().listen(
          (recipes) {
        _recipes = recipes;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _loading = false;
        _error = Messages.savedLoadError;
        notifyListeners();
      },
    );
  }

  // Not awaited: the list updates from the live stream, also offline.
  void unsave(String recipeKey, void Function(String message) onError) {
    _repository.unsave(recipeKey).catchError((Object _) {
      onError(Messages.firestoreError);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}