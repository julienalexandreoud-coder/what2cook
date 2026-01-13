import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme_constants.dart';

class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final TextEditingController _linkController = TextEditingController();
  bool isParsing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        title: Text(
          'Save New Recipe',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(FontAwesomeIcons.link, color: AppColors.primary, size: 32),
            ),
            const SizedBox(height: 32),
            Text(
              'Add a Recipe',
              style: GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Paste a link from your favorite blog, website, or social post. Gemini will parse the ingredients and steps.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 48),
            TextField(
              controller: _linkController,
              decoration: InputDecoration(
                hintText: 'https://www.tasty.co/recipe/...',
                prefixIcon: const Icon(FontAwesomeIcons.link, size: 16, color: AppColors.primary),
                suffixIcon: const Icon(Icons.content_paste, size: 20, color: AppColors.textSecondary),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: isParsing ? null : () => _handleSave(),
              child: isParsing 
                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary))
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.file_download_outlined),
                      SizedBox(width: 8),
                      Text('Save to Cookbook'),
                    ],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleSave() {
    setState(() => isParsing = true);
    // Simulate AI Parsing
    Future.delayed(const Duration(seconds: 2), () {
      setState(() => isParsing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Recipe parsed successfully!')),
      );
    });
  }
}
