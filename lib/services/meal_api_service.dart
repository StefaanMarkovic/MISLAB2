import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/meal_category.dart';

class MealApiService {
  static const _host = 'www.themealdb.com';

  Future<Map<String, dynamic>> _request(
      String endpoint, [
        Map<String, String>? parameters,
      ]) async {
    final uri = Uri.https(
      _host,
      '/api/json/v1/1/$endpoint',
      parameters,
    );

    final response = await http.get(uri).timeout(
      const Duration(seconds: 20),
    );

    if (response.statusCode != 200) {
      throw Exception('Грешка од серверот: ${response.statusCode}');
    }

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw Exception('Невалиден одговор од серверот.');
    }

    return data;
  }

  Future<List<MealCategory>> getCategories() async {
    final data = await _request('categories.php');
    final items = data['categories'] as List<dynamic>? ?? [];

    return items
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<MealSummary>> getMealsByCategory(String category) async {
    final data = await _request('filter.php', {'c': category});
    return _mealSummaries(data);
  }

  Future<List<MealSummary>> searchMealsInCategory(
      String query,
      String category,
      ) async {
    if (query.trim().isEmpty) {
      return getMealsByCategory(category);
    }

    final data = await _request('search.php', {'s': query.trim()});


    return _mealSummaries(data)
        .where(
          (meal) =>
      meal.category.toLowerCase() == category.toLowerCase(),
    )
        .toList();
  }

  Future<Meal> getMealById(String id) async {
    final data = await _request('lookup.php', {'i': id});
    return _firstMeal(data);
  }

  Future<Meal> getRandomMeal() async {
    final data = await _request('random.php');
    return _firstMeal(data);
  }

  List<MealSummary> _mealSummaries(Map<String, dynamic> data) {
    final items = data['meals'] as List<dynamic>? ?? [];

    return items
        .map((item) => MealSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Meal _firstMeal(Map<String, dynamic> data) {
    final items = data['meals'] as List<dynamic>? ?? [];

    if (items.isEmpty) {
      throw Exception('Рецептот не е пронајден.');
    }

    return Meal.fromJson(items.first as Map<String, dynamic>);
  }
}