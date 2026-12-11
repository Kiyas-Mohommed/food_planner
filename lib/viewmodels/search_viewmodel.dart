import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/api_helper.dart';
import '../services/cocktail_api_service.dart';
import '../services/meal_api_service.dart';
import '../utils/messages.dart';

class _Outcome {
  final List<Recipe> recipes;
  final String? error;
  _Outcome(this.recipes, [this.error]);
}

class SearchViewModel extends ChangeNotifier {
  final MealApiService _meals;
  final CocktailApiService _drinks;
  SearchViewModel(this._meals, this._drinks);

  List<Recipe> _results = [];
  bool _loading = false;
  String? _error; // both APIs failed
  String? _notice; // a hint, or one API failed
  int _requestId = 0;

  List<Recipe> get results => _results;
  bool get loading => _loading;
  String? get error => _error;
  String? get notice => _notice;

  // Default list so the screen is never blank.
  Future<void> loadDefault() => _loadFrom(
    _meals.searchByFirstLetter('a'),
    _drinks.searchByFirstLetter('a'),
  );

  Future<void> search(String text) async {
    final query = text.trim();
    if (query.isEmpty) {
      await loadDefault();
      return;
    }
    if (query.length < 3) {
      _notice = Messages.typeMore;
      notifyListeners();
      return;
    }
    await _loadFrom(_meals.searchByName(query), _drinks.searchByName(query));
  }

  Future<void> _loadFrom(
      Future<List<Recipe>> meals,
      Future<List<Recipe>> drinks,
      ) async {
    final requestId = ++_requestId;
    _loading = true;
    _error = null;
    _notice = null;
    notifyListeners();

    // Both APIs run at the same time.
    final outcomes = await Future.wait([_safe(meals), _safe(drinks)]);
    if (requestId != _requestId) return; // A newer search has started.

    final mealOutcome = outcomes[0];
    final drinkOutcome = outcomes[1];
    _results = [...mealOutcome.recipes, ...drinkOutcome.recipes];

    if (mealOutcome.error != null && drinkOutcome.error != null) {
      _error = mealOutcome.error;
    } else if (drinkOutcome.error != null) {
      _notice = Messages.drinksUnavailable;
    } else if (mealOutcome.error != null) {
      _notice = Messages.mealsUnavailable;
    }

    _loading = false;
    notifyListeners();
  }

  Future<_Outcome> _safe(Future<List<Recipe>> call) async {
    try {
      return _Outcome(await call);
    } on ApiException catch (e) {
      return _Outcome([], e.message);
    } catch (_) {
      return _Outcome([], Messages.generic);
    }
  }
}