class Recipe {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String duration;
  final String difficulty;
  final List<String> tags;
  final List<String> ingredients;
  final List<String> steps;
  final bool isFavorite;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.duration,
    required this.difficulty,
    required this.tags,
    this.ingredients = const [],
    this.steps = const [],
    this.isFavorite = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      duration: json['duration'] ?? '',
      difficulty: json['difficulty'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      ingredients: List<String>.from(json['ingredients'] ?? []),
      steps: List<String>.from(json['steps'] ?? []),
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}
