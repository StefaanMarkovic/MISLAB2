
class MealSummary {
  final String id;
  final String name;
  final String imageUrl;
  final String category;

  const MealSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
  });

  factory MealSummary.fromJson(Map<String, dynamic> json) {
    return MealSummary(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      category: json['strCategory']?.toString() ?? '',
    );
  }
}

class Ingredient {
  final String name;
  final String measure;

  const Ingredient({
    required this.name,
    required this.measure,
  });
}

class Meal {
  final String id;
  final String name;
  final String imageUrl;
  final String instructions;
  final String youtubeUrl;
  final List<Ingredient> ingredients;

  const Meal({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.instructions,
    required this.youtubeUrl,
    required this.ingredients,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];

    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i']?.toString() ?? '').trim();
      final measure = (json['strMeasure$i']?.toString() ?? '').trim();

      if (name.isNotEmpty) {
        ingredients.add(Ingredient(name: name, measure: measure));
      }
    }

    return Meal(
      id: json['idMeal']?.toString() ?? '',
      name: json['strMeal']?.toString() ?? '',
      imageUrl: json['strMealThumb']?.toString() ?? '',
      instructions: json['strInstructions']?.toString() ?? '',
      youtubeUrl: json['strYoutube']?.toString() ?? '',
      ingredients: ingredients,
    );
  }
}