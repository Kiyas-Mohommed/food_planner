import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/link_service.dart';

class RecipeViewModel extends ChangeNotifier {
  final Recipe recipe;
  final LinkService _links;

  RecipeViewModel(this.recipe, this._links);

  // Opens the recipe's video, or a YouTube search if it has none.
  Future<bool> watchVideo() {
    final url = recipe.videoUrl.isNotEmpty
        ? recipe.videoUrl
        : 'https://www.youtube.com/results?search_query='
        '${Uri.encodeQueryComponent('${recipe.name} recipe')}';
    return _links.open(url);
  }

  Future<bool> openLink(String url) => _links.open(url);
}