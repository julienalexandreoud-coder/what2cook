import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/theme_constants.dart';
import '../providers/app_provider.dart';
import '../models/inventory_item.dart';
import '../services/storage_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  bool isCamera = true;
  bool isScanning = false;
  
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  Category _selectedCategory = Category.fridge;
  final StorageService _storage = StorageService();
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isCamera ? Colors.black : AppColors.background,
      body: Stack(
        children: [
          isCamera ? _buildCameraView() : _buildManualForm(),
          _buildHeaderToggle(),
          if (isCamera) _buildFooterCapture(),
        ],
      ),
    );
  }

  Widget _buildHeaderToggle() {
    return Positioned(
      top: 60,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isCamera ? Colors.white.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: isCamera ? null : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildToggleButton('Manual', !isCamera),
              _buildToggleButton('Camera', isCamera),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToggleButton(String label, bool active) {
    return GestureDetector(
      onTap: () => setState(() {
        isCamera = (label == 'Camera');
        isScanning = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.black : (isCamera ? Colors.white : AppColors.textSecondary),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _handleCapture() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (!provider.isAuthenticated) return;

    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    setState(() => isScanning = true);

    final String? imageUrl = await _storage.uploadScannerImage(File(image.path), provider.user!.uid);
    
    if (imageUrl != null) {
      // Here we would call Gemini with the imageUrl
      // For now, let's pretend we parsed it
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Image uploaded! AI is analyzing...')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload failed'), backgroundColor: AppColors.error),
      );
    }

    setState(() => isScanning = false);
  }

  Widget _buildCameraView() {
    return Stack(
      children: [
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.85,
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 2),
              borderRadius: BorderRadius.circular(32),
              color: Colors.white.withOpacity(0.05),
            ),
            child: Stack(
              children: [
                _buildCorner(0, 0, 0, 0),
                _buildCorner(null, 0, 0, null),
                _buildCorner(0, null, null, 0),
                _buildCorner(null, null, null, null),
                
                if (isScanning) 
                  Positioned(
                    top: 0, bottom: 0, left: 0, right: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.primary, width: 4)),
                      ),
                    ).animate(onPlay: (c) => c.repeat(reverse: true)).moveY(begin: 0, end: 400, duration: 2.seconds),
                  ),

                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(FontAwesomeIcons.camera, color: Colors.white.withOpacity(0.2), size: 100),
                      const SizedBox(height: 24),
                      Text(
                        isScanning ? 'Uploading...' : 'Tap to scan ingredients',
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualForm() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 140, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Product Name', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildTextField(_nameController, 'e.g. Tomato'),
          const SizedBox(height: 24),
          const Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildTextField(_quantityController, 'e.g. 500g'),
          const SizedBox(height: 24),
          const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _buildCategoryDropdown(),
          const SizedBox(height: 48),
          ElevatedButton(
            onPressed: () async {
              if (_nameController.text.isNotEmpty) {
                await provider.addItem(
                  _nameController.text,
                  _selectedCategory,
                  DateTime.now().add(const Duration(days: 7)), // Default expiry
                  _quantityController.text,
                );
                _nameController.clear();
                _quantityController.clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Item added to kitchen!')),
                );
              }
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add),
                SizedBox(width: 8),
                Text('Add to Kitchen'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.divider),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Category>(
          value: _selectedCategory,
          isExpanded: true,
          onChanged: (Category? newValue) {
            if (newValue != null) setState(() => _selectedCategory = newValue);
          },
          items: Category.values.map<DropdownMenuItem<Category>>((Category value) {
            return DropdownMenuItem<Category>(
              value: value,
              child: Text(value.name[0].toUpperCase() + value.name.substring(1)),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: AppColors.divider)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: AppColors.divider)),
      ),
    );
  }

  Widget _buildFooterCapture() {
    return Positioned(
      bottom: 50, left: 0, right: 0,
      child: Center(
        child: GestureDetector(
          onTap: _handleCapture,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white.withOpacity(0.3), width: 2)),
            child: Container(
              width: 72, height: 72,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: Icon(isScanning ? Icons.hourglass_empty : Icons.camera_alt, color: Colors.black, size: 32),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCorner(double? top, double? left, double? right, double? bottom) {
     return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: Container(
        width: 30, height: 30,
        decoration: BoxDecoration(
          border: Border(
            top: top != null ? BorderSide(color: AppColors.primary, width: 4) : BorderSide.none,
            left: left != null ? BorderSide(color: AppColors.primary, width: 4) : BorderSide.none,
            right: right != null ? BorderSide(color: AppColors.primary, width: 4) : BorderSide.none,
            bottom: bottom != null ? BorderSide(color: AppColors.primary, width: 4) : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
