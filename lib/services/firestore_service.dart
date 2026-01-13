import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/inventory_item.dart';
import '../models/recipe.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Inventory Methods
  Stream<List<InventoryItem>> getInventory(String userId) {
    return _db.collection('users').doc(userId).collection('inventory').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return InventoryItem(
          id: doc.id,
          name: data['name'] ?? '',
          category: Category.values.firstWhere(
            (e) => e.name == data['category'],
            orElse: () => Category.other,
          ),
          expiryDate: (data['expiryDate'] as Timestamp).toDate(),
          quantity: data['quantity'] ?? '',
        );
      }).toList();
    });
  }

  Future<void> addInventoryItem(InventoryItem item, String userId) {
    return _db.collection('users').doc(userId).collection('inventory').add({
      'name': item.name,
      'category': item.category.name,
      'expiryDate': Timestamp.fromDate(item.expiryDate),
      'quantity': item.quantity,
    });
  }

  Future<void> removeInventoryItem(String id, String userId) {
    return _db.collection('users').doc(userId).collection('inventory').doc(id).delete();
  }

  Future<void> updateInventoryItem(InventoryItem item, String userId) {
    return _db.collection('users').doc(userId).collection('inventory').doc(item.id).update({
      'name': item.name,
      'category': item.category.name,
      'expiryDate': Timestamp.fromDate(item.expiryDate),
      'quantity': item.quantity,
    });
  }

  // Settings Methods
  Future<void> saveSettings(String diet, List<String> allergies, String userId) {
    return _db.collection('users').doc(userId).set({
      'diet': diet,
      'allergies': allergies,
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getSettings(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    return doc.data();
  }
}
