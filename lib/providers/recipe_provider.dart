import 'package:flutter/material.dart';
import '../models/recipe.dart';

class RecipeProvider with ChangeNotifier {
  final List<Recipe> _recipes = [
    Recipe(
      id: '1',
      title: 'Milk-Poached Chicken with Avocado Salsa',
      description: 'Tender chicken breast poached in whole milk for a silky texture, topped with a fresh salsa made from diced avocados and tomatoes.',
      imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=1000&auto=format&fit=crop',
      duration: '25 mins',
      difficulty: 'EASY',
      tags: ['#HIGH PROTEIN', '#LOW CARB', '#GLUTEN-FREE'],
    ),
    Recipe(
      id: '2',
      title: 'Zesty Salmon Bowl',
      description: 'Pan-seared salmon served over a bed of quinoa with fresh vegetables and a lime-cilantro dressing.',
      imageUrl: 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?q=80&w=1000&auto=format&fit=crop',
      duration: '30 mins',
      difficulty: 'MEDIUM',
      tags: ['#OMEGA-3', '#CLEAN EATING'],
    ),
  ];

  List<Recipe> get recipes => [..._recipes];

  void toggleFavorite(String id) {
    // Logic to toggle favorite
    notifyListeners();
  }
}
