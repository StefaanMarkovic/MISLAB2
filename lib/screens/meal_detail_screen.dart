
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String? mealId;
  final bool random;

  const MealDetailScreen({
    super.key,
    required this.mealId,
  }) : random = false;

  const MealDetailScreen.random({super.key})
      : mealId = null,
        random = true;

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApiService _api = MealApiService();
  late Future<Meal> _mealFuture;

  @override
  void initState() {
    super.initState();
    _mealFuture = _loadMeal();
  }

  Future<Meal> _loadMeal() {
    return widget.random
        ? _api.getRandomMeal()
        : _api.getMealById(widget.mealId!);
  }

  void _retry() {
    setState(() => _mealFuture = _loadMeal());
  }

  Future<void> _openYoutube(String url) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не може да се отвори YouTube линкот.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не може да се отвори YouTube линкот.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.random ? 'Рандом рецепт' : 'Детали за рецепт'),
      ),
      body: FutureBuilder<Meal>(
        future: _mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Не може да се вчита рецептот.'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _retry,
                    child: const Text('Обиди се повторно'),
                  ),
                ],
              ),
            );
          }

          final meal = snapshot.data;
          if (meal == null) {
            return const Center(child: Text('Рецептот не е пронајден.'));
          }

          final String? youtubeUrl = meal.youtubeUrl;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        meal.imageUrl,
                        width: double.infinity,
                        height: 300,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(
                          height: 300,
                          child: Center(
                            child: Icon(Icons.restaurant, size: 80),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      meal.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Состојки',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    ...meal.ingredients.map(
                          (ingredient) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          '• ${ingredient.measure} ${ingredient.name}',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Инструкции',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(meal.instructions),
                    if (youtubeUrl != null && youtubeUrl.trim().isNotEmpty) ...[
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        onPressed: () => _openYoutube(youtubeUrl),
                        icon: const Icon(Icons.play_circle_outline),
                        label: const Text('Погледни на YouTube'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}