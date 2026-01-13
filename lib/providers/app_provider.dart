import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recipe.dart';
import '../models/inventory_item.dart';
import '../services/gemini_service.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'dart:async';

class AppProvider with ChangeNotifier {
  final GeminiService _gemini = GeminiService();
  final FirestoreService _firestore = FirestoreService();
  final AuthService _auth = AuthService();

  List<InventoryItem> _inventory = [];
  List<Recipe> _recipes = [];
  User? _currentUser;

  Category _selectedCategory = Category.fridge;
  String _recipeSortBy = 'Best Match';
  
  // Settings
  String _selectedDiet = 'None';
  List<String> _allergies = [];
  bool _notificationsEnabled = true;

  StreamSubscription? _inventorySubscription;
  StreamSubscription? _authSubscription;

  AppProvider() {
    _init();
  }

  void _init() {
    _authSubscription = _auth.user.listen((user) {
      _currentUser = user;
      if (user != null) {
        _loadUserData(user.uid);
      } else {
        _clearData();
      }
      notifyListeners();
    });
  }

  void _loadUserData(String userId) async {
    // Load settings from Firestore
    final settings = await _firestore.getSettings(userId);
    if (settings != null) {
      _selectedDiet = settings['diet'] ?? 'None';
      _allergies = List<String>.from(settings['allergies'] ?? []);
    }

    // Subscribe to user-specific inventory
    _inventorySubscription?.cancel();
    _inventorySubscription = _firestore.getInventory(userId).listen((items) {
      _inventory = items;
      notifyListeners();
    });
  }

  void _clearData() {
    _inventorySubscription?.cancel();
    _inventory = [];
    _selectedDiet = 'None';
    _allergies = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _inventorySubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }

  // Auth Getters
  bool get isAuthenticated => _currentUser != null;
  User? get user => _currentUser;

  // Data Getters
  List<InventoryItem> get inventory => _inventory;
  String get selectedDiet => _selectedDiet;
  List<String> get allergies => [..._allergies];
  bool get notificationsEnabled => _notificationsEnabled;
  
  List<Recipe> get recipes {
    List<Recipe> sorted = [..._recipes];
    if (_recipeSortBy == 'Duration') {
      sorted.sort((a, b) => a.duration.compareTo(b.duration));
    } else if (_recipeSortBy == 'Difficulty') {
      sorted.sort((a, b) => a.difficulty.compareTo(b.difficulty));
    }
    return sorted;
  }
  Category get selectedCategory => _selectedCategory;
  List<InventoryItem> get selectedForCreation => _inventory.where((e) => e.isSelected).toList();
  bool get hasExpiringSoon => _inventory.any((e) => e.isExpiringSoon);

  void setCategory(Category cat) {
    _selectedCategory = cat;
    notifyListeners();
  }

  void toggleItemSelection(String id) {
    final index = _inventory.indexWhere((e) => e.id == id);
    if (index != -1) {
      _inventory[index].isSelected = !_inventory[index].isSelected;
      notifyListeners();
    }
  }

  void selectExpiringItems() {
    for (var item in _inventory) {
      if (item.isExpiringSoon) item.isSelected = true;
    }
    notifyListeners();
  }

  void clearSelection() {
    for (var item in _inventory) {
      item.isSelected = false;
    }
    notifyListeners();
  }

  void updateSort(String sortBy) {
    _recipeSortBy = sortBy;
    notifyListeners();
  }

  Future<void> addItem(String name, Category category, DateTime expiry, String quantity) async {
    if (_currentUser == null) return;
    final item = InventoryItem(
      id: '',
      name: name,
      category: category,
      expiryDate: expiry,
      quantity: quantity,
    );
    await _firestore.addInventoryItem(item, _currentUser!.uid);
  }

  Future<void> removeItem(String id) async {
    if (_currentUser == null) return;
    await _firestore.removeInventoryItem(id, _currentUser!.uid);
  }

  Future<void> createRecipes() async {
    final selected = selectedForCreation;
    if (selected.isEmpty) return;
    
    final results = await _gemini.generateRecipesFromInventory(
      selected, 
      diet: _selectedDiet, 
      allergies: _allergies
    );
    // _recipes = results; 
    notifyListeners();
  }

  // Settings Setters
  Future<void> setDiet(String diet) async {
    if (_currentUser == null) return;
    _selectedDiet = diet;
    notifyListeners();
    await _firestore.saveSettings(_selectedDiet, _allergies, _currentUser!.uid);
    createRecipes(); 
  }

  Future<void> addAllergy(String allergy) async {
    if (_currentUser == null) return;
    if (!_allergies.contains(allergy)) {
      _allergies.add(allergy);
      notifyListeners();
      await _firestore.saveSettings(_selectedDiet, _allergies, _currentUser!.uid);
    }
  }

  Future<void> removeAllergy(String allergy) async {
    if (_currentUser == null) return;
    _allergies.remove(allergy);
    notifyListeners();
    await _firestore.saveSettings(_selectedDiet, _allergies, _currentUser!.uid);
  }

  void setNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void signOut() {
    _auth.signOut();
  }
}
