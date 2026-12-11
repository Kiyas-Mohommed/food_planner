enum RecipeType { meal, drink }

class Ingredient {
  final String name;
  final String measure;
  const Ingredient({required this.name, required this.measure});
}

class Recipe {
  final RecipeType type;
  final String apiId;
  final String name;
  final String imageUrl;
  final String category;
  final String areaOrAlcoholic; // meal: area, drink: alcoholic status
  final String instructions;
  final String videoUrl;
  final String sourceUrl;
  final List<Ingredient> ingredients;

  const Recipe({
    required this.type,
    required this.apiId,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.areaOrAlcoholic,
    required this.instructions,
    required this.videoUrl,
    required this.sourceUrl,
    required this.ingredients,
  });

  // Meal and drink IDs can overlap, so the type is part of the key.
  String get key => '${type.name}_$apiId';

  // Splits the instructions into steps (one per line).
  List<String> get steps {
    final stepLabel = RegExp(r'^(step\s*)?\d+[.):]?$', caseSensitive: false);
    final numberPrefix = RegExp(r'^(step\s*)?\d+[.):]\s+', caseSensitive: false);
    return instructions
        .split(RegExp(r'[\r\n]+'))
        .map((line) => line.trim().replaceFirst(numberPrefix, ''))
        .where((line) => line.isNotEmpty && !stepLabel.hasMatch(line))
        .toList();
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'apiId': apiId,
      'name': name,
      'imageUrl': imageUrl,
      'category': category,
      'areaOrAlcoholic': areaOrAlcoholic,
      'instructions': instructions,
      'videoUrl': videoUrl,
      'sourceUrl': sourceUrl,
      'ingredients': ingredients
          .map((item) => {'name': item.name, 'measure': item.measure})
          .toList(),
    };
  }

  factory Recipe.fromMap(Map<String, dynamic> map) {
    final rawIngredients = (map['ingredients'] as List?) ?? [];
    return Recipe(
      type: map['type'] == 'drink' ? RecipeType.drink : RecipeType.meal,
      apiId: _text(map['apiId']),
      name: _text(map['name']),
      imageUrl: _text(map['imageUrl']),
      category: _text(map['category']),
      areaOrAlcoholic: _text(map['areaOrAlcoholic']),
      instructions: _text(map['instructions']),
      videoUrl: _text(map['videoUrl']),
      sourceUrl: _text(map['sourceUrl']),
      ingredients: rawIngredients.map((item) {
        final entry = Map<String, dynamic>.from(item as Map);
        return Ingredient(
          name: _text(entry['name']),
          measure: _text(entry['measure']),
        );
      }).toList(),
    );
  }

  factory Recipe.fromMealJson(Map<String, dynamic> json) {
    return Recipe(
      type: RecipeType.meal,
      apiId: _text(json['idMeal']),
      name: _text(json['strMeal']),
      imageUrl: _text(json['strMealThumb']),
      category: _text(json['strCategory']),
      areaOrAlcoholic: _text(json['strArea']),
      instructions: _text(json['strInstructions']),
      videoUrl: _text(json['strYoutube']),
      sourceUrl: _text(json['strSource']),
      ingredients: _ingredients(json, 20),
    );
  }

  factory Recipe.fromDrinkJson(Map<String, dynamic> json) {
    return Recipe(
      type: RecipeType.drink,
      apiId: _text(json['idDrink']),
      name: _text(json['strDrink']),
      imageUrl: _text(json['strDrinkThumb']),
      category: _text(json['strCategory']),
      areaOrAlcoholic: _text(json['strAlcoholic']),
      instructions: _text(json['strInstructions']),
      videoUrl: _text(json['strVideo']),
      sourceUrl: '', // The drinks API has no source link.
      ingredients: _ingredients(json, 15),
    );
  }
}

// Turns null into an empty string and trims spaces.
String _text(dynamic value) => (value ?? '').toString().trim();

// The APIs send ingredients as strIngredient1..N and strMeasure1..N.
List<Ingredient> _ingredients(Map<String, dynamic> json, int max) {
  final list = <Ingredient>[];
  for (var i = 1; i <= max; i++) {
    final name = _text(json['strIngredient$i']);
    if (name.isEmpty) continue;
    list.add(Ingredient(name: name, measure: _text(json['strMeasure$i'])));
  }
  return list;
}