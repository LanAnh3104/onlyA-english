import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class PersonalizationService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var recommendedLessons = <Map<String, dynamic>>[].obs;

  Future<void> fetchRecommendations() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // 1. Get user profile
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = userDoc.data() as Map<String, dynamic>;
      final level = userData['level'] ?? 1;

      // 2. Simple Rule-based recommendation
      // Fetch some lessons and filter based on level
      final lessonsQuery = await _firestore
          .collection('lessons')
          .limit(10)
          .get();

      final allLessons = lessonsQuery.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // Recommended based on Level matching (simplified)
      recommendedLessons.value = allLessons.where((lesson) {
        final lessonLevel = lesson['level'] ?? 1;
        return (lessonLevel - level).abs() <= 1;
      }).toList();

      if (recommendedLessons.isEmpty) {
        recommendedLessons.value = allLessons.take(3).toList();
      }
    } catch (e) {
      print("Error fetching recommendations: $e");
    }
  }
}
