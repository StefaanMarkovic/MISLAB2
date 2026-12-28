import 'package:flutter/material.dart';

import 'screens/categories_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'screens/meals_screen.dart';

void main() {
  runApp(const RecipeApp());
}

class RecipeApp extends StatelessWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const RecipeHome(),
    );
  }
}

class RecipeHome extends StatelessWidget {
  const RecipeHome({super.key});

  @override
  Widget build(BuildContext context) {
    return CategoriesScreen(
      onCategorySelected: (category) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MealsScreen(
              category: category,
              onMealSelected: (meal) {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MealDetailScreen(mealId: meal.id),
                  ),
                );
              },
            ),
          ),
        );
      },
      onRandomRecipe: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const MealDetailScreen.random(),
          ),
        );
      },
    );
  }
}