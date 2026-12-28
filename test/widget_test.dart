import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/models/meal_category.dart';

void main() {
  test('Ги чита податоците за категорија од API', () {
    final category = MealCategory.fromJson({
      'idCategory': '3',
      'strCategory': 'Dessert',
      'strCategoryThumb': 'https://example.com/dessert.png',
      'strCategoryDescription': 'Sweet recipes',
    });

    expect(category.id, '3');
    expect(category.name, 'Dessert');
    expect(category.description, 'Sweet recipes');
  });
}
