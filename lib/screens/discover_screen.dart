import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../theme/theme_constants.dart';
import '../providers/app_provider.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_screen.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddRecipeScreen())),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider),
              ),
              child: const Icon(FontAwesomeIcons.link, size: 16, color: AppColors.primary),
            ),
          ),
        ),
        title: Text(
          'Suggestions',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Clear All', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Crave something specific? (e.g. Pasta)',
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _buildSortChip(context, provider, 'Best Match'),
                _buildSortChip(context, provider, 'Duration'),
                _buildSortChip(context, provider, 'Difficulty'),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => provider.createRecipes(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: provider.recipes.length + 1,
                itemBuilder: (context, index) {
                  if (index == provider.recipes.length) {
                    return _buildLoadMore(provider);
                  }
                  return RecipeCard(recipe: provider.recipes[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip(BuildContext context, AppProvider provider, String label) {
    // Note: The logic for toggling sort isn't perfect here but matches visual
    final isSelected = true; // Placeholder for current sort
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        onSelected: (v) => provider.updateSort(label),
        backgroundColor: Colors.white,
        selectedColor: AppColors.secondary,
        labelStyle: TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
    );
  }

  Widget _buildLoadMore(AppProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24.0),
      child: Center(
        child: TextButton.icon(
          onPressed: () => provider.createRecipes(),
          icon: const Icon(Icons.refresh, color: AppColors.primary),
          label: const Text('Load More Ideas', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
