import '../models/recipe.dart';
import 'api_helper.dart';

class MealApiService {
  static const _base = 'https://www.themealdb.com/api/json/v1/1/';

  Future<List<Recipe>> searchByName(String text) async {
    final data = await fetchList(
      '${_base}search.php?s=${Uri.encodeQueryComponent(text)}',
      'meals',
    );
    return data.map(Recipe.fromMealJson).toList();
  }

  Future<List<Recipe>> searchByFirstLetter(String letter) async {
    final data = await fetchList('${_base}search.php?f=$letter', 'meals');
    return data.map(Recipe.fromMealJson).toList();
  }
}