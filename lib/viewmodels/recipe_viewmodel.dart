import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../repositories/saved_recipes_repository.dart';
import '../services/link_service.dart';
import '../utils/messages.dart';

class RecipeViewModel extends ChangeNotifier {
  final Recipe recipe;
  final LinkService _links;
  final SavedRecipesRepository _saved;
  StreamSubscription<SavedStatus>? _subscription;

  bool _isSaved = false;
  bool _hasPendingWrites = false;

  bool get isSaved => _isSaved;
  bool get hasPendingWrites => _hasPendingWrites;

  RecipeViewModel(this.recipe, this._links, this._saved) {
    _subscription = _saved.status(recipe.key).listen(
          (status) {
        _isSaved = status.isSaved;
        _hasPendingWrites = status.pending;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  // Starts the write without waiting. The screen updates from the live
  // status stream, which also works offline.
  void toggleSaved(void Function(String message) onError) {
    final write = _isSaved ? _saved.unsave(recipe.key) : _saved.save(recipe);
    write.catchError((Object _) {
      onError(Messages.firestoreError);
    });
  }

  // Opens the recipe's video, or a YouTube search if it has none.
  Future<bool> watchVideo() {
    final url = recipe.videoUrl.isNotEmpty
        ? recipe.videoUrl
        : 'https://www.youtube.com/results?search_query='
        '${Uri.encodeQueryComponent('${recipe.name} recipe')}';
    return _links.open(url);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}