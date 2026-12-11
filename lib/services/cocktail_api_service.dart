import '../models/recipe.dart';
import 'api_helper.dart';

class CocktailApiService {
  static const _base = 'https://www.thecocktaildb.com/api/json/v1/1/';

  Future<List<Recipe>> searchByName(String text) async {
    final data = await fetchList(
      '${_base}search.php?s=${Uri.encodeQueryComponent(text)}',
      'drinks',
    );
    return data.map(Recipe.fromDrinkJson).toList();
  }

  Future<List<Recipe>> searchByFirstLetter(String letter) async {
    final data = await fetchList('${_base}search.php?f=$letter', 'drinks');
    return data.map(Recipe.fromDrinkJson).toList();
  }
}