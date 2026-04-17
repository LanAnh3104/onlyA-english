// ignore_for_file: unnecessary_cast

import 'package:cloud_firestore/cloud_firestore.dart';

class ListeningService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> getLessons() async {
    try {
      final snapshot = await _db.collection('lessons').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        final rawSections = data['sections'];
        List<dynamic> sections = [];

        if (rawSections is List) {
          sections = rawSections;
        } else if (rawSections is Map) {
          final sortedEntries = rawSections.entries.toList()
            ..sort((a, b) => a.key.compareTo(b.key));
          sections = sortedEntries.map((e) => e.value).toList();
        }

        return {
          'id': doc.id,
          'title': data['title'] ?? '',
          'sections': sections,
        };
      }).toList();
    } catch (e) {
      print("Lỗi khi lấy lessons: $e");
      return [];
    }
  }
}
