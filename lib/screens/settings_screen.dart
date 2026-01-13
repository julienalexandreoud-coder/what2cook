import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/theme_constants.dart';
import '../providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final List<String> dietaryOptions = [
      'None', 'Vegetarian', 'Vegan', 'Pescatarian', 'Keto', 'Paleo', 'Gluten Free'
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Settings & Preferences',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(FontAwesomeIcons.sliders, 'General'),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  _buildSettingItem(FontAwesomeIcons.globe, 'Language', trailing: _buildDropdown('English')),
                  const Divider(height: 1, indent: 60),
                  _buildSettingItem(FontAwesomeIcons.scaleBalanced, 'Units', trailing: const Text('Imperial', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))),
                  const Divider(height: 1, indent: 60),
                  _buildSettingItem(FontAwesomeIcons.bell, 'Notifications', trailing: Switch(
                    value: provider.notificationsEnabled,
                    onChanged: (v) => provider.setNotifications(v),
                    activeColor: AppColors.primary,
                  )),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader(FontAwesomeIcons.leaf, 'Dietary Preferences'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dietaryOptions.map((diet) => _buildSelectionChip(provider, diet)).toList(),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader(FontAwesomeIcons.circleExclamation, 'Allergies & Dislikes'),
            _buildAllergyInput(context, provider),
            const SizedBox(height: 12),
            if (provider.allergies.isEmpty)
              const Text(
                'No restrictions added.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontStyle: FontStyle.italic),
              )
            else
            Wrap(
                spacing: 8,
                children: provider.allergies.map((a) => Chip(
                  label: Text(a),
                  onDeleted: () => provider.removeAllergy(a),
                  backgroundColor: AppColors.error.withOpacity(0.1),
                  labelStyle: const TextStyle(color: AppColors.error),
                )).toList(),
              ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () {
                provider.signOut();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: AppColors.error.withOpacity(0.1),
                foregroundColor: AppColors.error,
                elevation: 0,
                side: const BorderSide(color: AppColors.error),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout),
                  SizedBox(width: 8),
                  Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, size: 20, color: title.contains('Dietary') ? AppColors.primary : (title.contains('Allergies') ? AppColors.error : AppColors.textPrimary)),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(IconData icon, String title, {required Widget trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildDropdown(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
          const Icon(Icons.keyboard_arrow_down, size: 16, color: AppColors.textSecondary),
        ],
      ),
    );
  }

  Widget _buildSelectionChip(AppProvider provider, String label) {
    bool isSelected = provider.selectedDiet == label;
    return GestureDetector(
      onTap: () => provider.setDiet(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: isSelected ? Colors.transparent : AppColors.divider),
          boxShadow: isSelected ? [
            BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
          ] : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildAllergyInput(BuildContext context, AppProvider provider) {
    final controller = TextEditingController();
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'e.g. Peanuts, Shellfish...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: AppColors.divider)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: AppColors.divider)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            ),
            onSubmitted: (v) {
              if (v.isNotEmpty) {
                provider.addAllergy(v);
                controller.clear();
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () {
            if (controller.text.isNotEmpty) {
              provider.addAllergy(controller.text);
              controller.clear();
            }
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: AppColors.secondary, shape: BoxShape.circle),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }
}
