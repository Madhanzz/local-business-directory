import 'package:cloud_firestore/cloud_firestore.dart';

class BusinessService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitRating(String businessId, double newRating) async {
    final docRef = _firestore.collection('businesses').doc(businessId);
    final docSnapshot = await docRef.get();

    if (docSnapshot.exists) {
      final currentData = docSnapshot.data()!;
      final currentAverage = currentData['averageRating'] ?? 0.0;
      final currentCount = currentData['ratingsCount'] ?? 0;

      final newCount = currentCount + 1;
      final updatedAverage = ((currentAverage * currentCount) + newRating) / newCount;

      await docRef.update({
        'averageRating': updatedAverage,
        'ratingsCount': newCount,
      });
    }
  }
}
