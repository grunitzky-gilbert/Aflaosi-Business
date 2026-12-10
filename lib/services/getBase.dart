
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class BaseUrlManager {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Singleton instance
  static final BaseUrlManager _instance = BaseUrlManager._internal();
  factory BaseUrlManager() => _instance;
  BaseUrlManager._internal();

  String? _baseUrl;

  // Get the base URL (with caching)
  Future<String> getBaseUrl() async {
    // Return cached value if available
    if (_baseUrl != null) return _baseUrl!;

    // Fetch from Firestore if not cached
    try {
      final doc = await _firestore.collection("URL").doc('id').get();
      if (doc.exists && doc.data() != null) {
        _baseUrl = doc.data()!['data']['baseUrl'] as String;
        return _baseUrl!;
      }
      throw Exception('Base URL not found in Firestore');
    } catch (e) {
      // You might want to return a default URL or handle the error differently
      throw Exception('Failed to fetch base URL: $e');
    }
  }

  // Clear cached URL (optional)
  void clearCache() {
    _baseUrl = null;
  }
}