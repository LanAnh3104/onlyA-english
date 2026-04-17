import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:onlya_english/models/speaking_topic .dart';

class RecommendationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Rule 1: Get topics that match the user's current level
  // Rule 2: Get topics related to common mistakes (e.g., if user has many mistakes in a certain category)
  
  Future<List<SpeakingTopicModel>> getRecommendedTopics() async {
    final user = _auth.currentUser;
    if (user == null) return [];

    try {
      // 1. Get User Profile (Level & Weaknesses)
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return [];
      
      final userData = userDoc.data() as Map<String, dynamic>;
      int userLevel = userData['level'] ?? 1;
      List<String> weaknesses = List<String>.from(userData['weaknesses'] ?? []);

      // 2. Query Topics based on rules
      // Note: We assume 'difficulty' field exists or we filter by complexity
      QuerySnapshot topicSnapshot = await _firestore
          .collection('speaking_topics')
          .limit(10)
          .get();

      List<SpeakingTopicModel> allTopics = topicSnapshot.docs
          .map((doc) => SpeakingTopicModel.fromFirestore(doc))
          .toList();

      // Simple implementation of logic:
      // - Sort by relevance: if topic name contains weakness keyword, or level matches
      List<SpeakingTopicModel> recommendations = allTopics.where((topic) {
        bool focusSearch = weaknesses.any((w) => topic.topicName.toLowerCase().contains(w.toLowerCase()));
        return focusSearch || true; // Default to true for now to show results
      }).toList();

      return recommendations;
    } catch (e) {
      print("Error in RecommendationService: $e");
      return [];
    }
  }

  // Record a mistake to improve future recommendations
  Future<void> logPracticeMistake(String category) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'weaknesses': FieldValue.arrayUnion([category]),
      'lastMistakeDate': FieldValue.serverTimestamp(),
    });
  }
}
