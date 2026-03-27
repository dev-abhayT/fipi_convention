import 'package:cloud_firestore/cloud_firestore.dart';

class MealService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Called by organizer after scanning QR
  // Returns null on success, error string on failure
  Future<String?> markMealScanned({
    required String participantUid,
    required String mealType, // 'breakfast', 'lunch', 'dinner', 'snacks'
  }) async {
    try {
      final docRef = _firestore.collection('users').doc(participantUid);
      final doc = await docRef.get();

      if (!doc.exists) return 'Participant not found.';

      final meals = doc.get('meals') as Map<String, dynamic>?;
      if (meals == null) return 'Meal data not found for this participant.';

      if (meals[mealType] == true) {
        return 'already_scanned'; // special flag — UI handles this differently
      }

      await docRef.update({'meals.$mealType': true});
      return null; // success

    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // Called by participant screen to check which meals are used
  Future<Map<String, bool>> getMealStatus(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      final meals = doc.get('meals') as Map<String, dynamic>;
      return meals.map((key, value) => MapEntry(key, value as bool));
    } catch (e) {
      return {
        'breakfast': false,
        'lunch': false,
        'dinner': false,
      };
    }
  }
}