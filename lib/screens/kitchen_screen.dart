import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme_constants.dart';
import '../providers/app_provider.dart';
import '../models/inventory_item.dart';
import 'settings_screen.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final selectedCount = provider.selectedForCreation.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('My Kitchen', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: AppColors.textPrimary),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              if (provider.hasExpiringSoon) _buildExpiringBanner(context, provider),
              _buildCategoryFilters(provider),
              Expanded(
                child: _buildInventoryList(provider),
              ),
            ],
          ),
          if (selectedCount > 0)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: _buildCreateFAB(context, provider, selectedCount),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildExpiringBanner(BuildContext context, AppProvider provider) {
    return GestureDetector(
      onTap: () => provider.selectExpiringItems(),
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFF9800).withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFF9800).withOpacity(0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFFF9800)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Some items are expiring soon! Tap to select them and create a recipe.',
                style: TextStyle(color: Color(0xFFE65100), fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilters(AppProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: Category.values.map((cat) {
          final isSelected = provider.selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(cat.name[0].toUpperCase() + cat.name.substring(1)),
              selected: isSelected,
              onSelected: (_) => provider.setCategory(cat),
              selectedColor: AppColors.secondary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInventoryList(AppProvider provider) {
    final filteredItems = provider.inventory.where((item) => item.category == provider.selectedCategory).toList();
    
    if (provider.selectedCategory == Category.spices) {
      return _buildSpicesChecklist(provider, filteredItems);
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: filteredItems.length,
      itemBuilder: (context, index) {
        final item = filteredItems[index];
        return _buildInventoryItem(provider, item);
      },
    );
  }

  Widget _buildInventoryItem(AppProvider provider, InventoryItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: item.isSelected ? AppColors.primary : AppColors.divider),
      ),
      child: ListTile(
        onTap: () => provider.toggleItemSelection(item.id),
        leading: Checkbox(
          value: item.isSelected,
          onChanged: (_) => provider.toggleItemSelection(item.id),
          activeColor: AppColors.primary,
          checkColor: AppColors.secondary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Qty: ${item.quantity} • Exp: ${item.expiryDate.day}/${item.expiryDate.month}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit_outlined, size: 20), onPressed: () {}),
            IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20), onPressed: () => provider.removeItem(item.id)),
          ],
        ),
      ),
    );
  }

  Widget _buildSpicesChecklist(AppProvider provider, List<InventoryItem> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.5,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: () => provider.toggleItemSelection(item.id),
          child: Container(
            decoration: BoxDecoration(
              color: item.isSelected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.divider),
            ),
            alignment: Alignment.center,
            child: Text(
              item.name,
              style: TextStyle(
                color: item.isSelected ? AppColors.secondary : AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCreateFAB(BuildContext context, AppProvider provider, int count) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        fixedSize: const Size(200, 56),
        backgroundColor: AppColors.primary,
        elevation: 8,
        shadowColor: AppColors.primary.withOpacity(0.5),
      ),
      onPressed: () {
        provider.createRecipes();
        // Feedback
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Generating recipes for $count items...')),
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome, color: AppColors.secondary),
          const SizedBox(width: 8),
          Text('CREATE ($count)', style: const TextStyle(color: AppColors.secondary)),
        ],
      ),
    );
  }
}
