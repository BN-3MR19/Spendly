import 'package:flutter/material.dart';
import '../models/prediction_models.dart';

/// Engine 3: Smart Category Classifier
/// Uses NLP-based classification with fuzzy matching
class CategoryClassifier {
  // Category keywords database
  static final Map<String, _CategoryData> _categoryDatabase = {
    'food': _CategoryData(
      keywords: ['restaurant', 'food', 'lunch', 'dinner', 'breakfast', 'cafe', 
                 'coffee', 'pizza', 'burger', 'meal', 'eat', 'dining', 'snack',
                 'mcdonald', 'kfc', 'subway', 'starbucks', 'dominos'],
      icon: Icons.restaurant,
    ),
    'entertainment': _CategoryData(
      keywords: ['netflix', 'spotify', 'movie', 'cinema', 'game', 'gaming',
                 'concert', 'theater', 'hulu', 'disney', 'youtube', 'prime',
                 'music', 'stream', 'subscription', 'entertainment'],
      icon: Icons.movie,
    ),
    'transport': _CategoryData(
      keywords: ['uber', 'lyft', 'taxi', 'bus', 'train', 'metro', 'gas',
                 'fuel', 'parking', 'car', 'transport', 'travel', 'flight',
                 'airline', 'ticket', 'toll'],
      icon: Icons.directions_car,
    ),
    'shopping': _CategoryData(
      keywords: ['amazon', 'ebay', 'shop', 'store', 'mall', 'clothing',
                 'clothes', 'fashion', 'electronics', 'walmart', 'target',
                 'purchase', 'buy', 'online'],
      icon: Icons.shopping_bag,
    ),
    'health': _CategoryData(
      keywords: ['pharmacy', 'medicine', 'doctor', 'hospital', 'clinic',
                 'health', 'medical', 'dentist', 'prescription', 'insurance',
                 'gym', 'fitness'],
      icon: Icons.local_hospital,
    ),
    'utilities': _CategoryData(
      keywords: ['electric', 'electricity', 'water', 'gas', 'internet',
                 'phone', 'mobile', 'utility', 'bill', 'rent', 'mortgage'],
      icon: Icons.receipt_long,
    ),
    'education': _CategoryData(
      keywords: ['school', 'university', 'college', 'course', 'book',
                 'tuition', 'education', 'learn', 'study', 'class', 'udemy',
                 'coursera'],
      icon: Icons.school,
    ),
    'other': _CategoryData(
      keywords: ['other', 'misc', 'miscellaneous', 'general'],
      icon: Icons.more_horiz,
    ),
  };

  /// Predict category from transaction description
  /// 
  /// [description] - Transaction description or merchant name
  /// Returns category prediction with confidence score
  static CategoryPrediction predictCategory(String description) {
    if (description.trim().isEmpty) {
      return CategoryPrediction(
        category: 'other',
        confidence: 0.5,
        alternativeMatches: [],
      );
    }

    final normalizedDesc = description.toLowerCase().trim();
    
    // Calculate scores for each category
    final Map<String, double> categoryScores = {};
    
    for (var entry in _categoryDatabase.entries) {
      final category = entry.key;
      final data = entry.value;
      
      double score = _calculateCategoryScore(normalizedDesc, data.keywords);
      categoryScores[category] = score;
    }

    // Sort categories by score
    final sortedCategories = categoryScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Get best match
    final bestCategory = sortedCategories[0].key;
    final confidence = sortedCategories[0].value;

    // Get alternative matches (top 3, excluding best)
    final alternatives = <CategoryMatch>[];
    for (int i = 1; i < sortedCategories.length && i < 4; i++) {
      if (sortedCategories[i].value > 0.2) {
        alternatives.add(CategoryMatch(
          category: sortedCategories[i].key,
          score: sortedCategories[i].value,
          icon: _categoryDatabase[sortedCategories[i].key]!.icon,
        ));
      }
    }

    return CategoryPrediction(
      category: bestCategory,
      confidence: confidence,
      alternativeMatches: alternatives,
    );
  }

  /// Calculate category match score for a description
  static double _calculateCategoryScore(String description, List<String> keywords) {
    double maxScore = 0.0;

    for (var keyword in keywords) {
      // Exact match gets highest score
      if (description.contains(keyword)) {
        maxScore = 1.0;
        break;
      }

      // Fuzzy match using Levenshtein distance
      final words = description.split(RegExp(r'\s+'));
      for (var word in words) {
        final similarity = _levenshteinSimilarity(word, keyword);
        if (similarity > maxScore) {
          maxScore = similarity;
        }
      }
    }

    return maxScore;
  }

  /// Calculate similarity using Levenshtein distance
  /// Returns value between 0 (no match) and 1 (perfect match)
  static double _levenshteinSimilarity(String s1, String s2) {
    if (s1 == s2) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;

    final distance = _levenshteinDistance(s1, s2);
    final maxLength = s1.length > s2.length ? s1.length : s2.length;
    
    // Convert distance to similarity (0-1 scale)
    final similarity = 1.0 - (distance / maxLength);
    
    // Only return significant similarities (threshold 0.7)
    return similarity >= 0.7 ? similarity : 0.0;
  }

  /// Calculate Levenshtein distance between two strings
  static int _levenshteinDistance(String s1, String s2) {
    final len1 = s1.length;
    final len2 = s2.length;

    // Create distance matrix
    List<List<int>> matrix = List.generate(
      len1 + 1,
      (i) => List.filled(len2 + 1, 0),
    );

    // Initialize first row and column
    for (int i = 0; i <= len1; i++) {
      matrix[i][0] = i;
    }
    for (int j = 0; j <= len2; j++) {
      matrix[0][j] = j;
    }

    // Calculate distances
    for (int i = 1; i <= len1; i++) {
      for (int j = 1; j <= len2; j++) {
        final cost = s1[i - 1] == s2[j - 1] ? 0 : 1;
        matrix[i][j] = [
          matrix[i - 1][j] + 1, // deletion
          matrix[i][j - 1] + 1, // insertion
          matrix[i - 1][j - 1] + cost, // substitution
        ].reduce((a, b) => a < b ? a : b);
      }
    }

    return matrix[len1][len2];
  }

  /// Get icon for a category
  static IconData getIconForCategory(String category) {
    return _categoryDatabase[category]?.icon ?? Icons.more_horiz;
  }

  /// Get all available categories
  static List<String> getAllCategories() {
    return _categoryDatabase.keys.toList();
  }
}

/// Helper class for category data
class _CategoryData {
  final List<String> keywords;
  final IconData icon;

  _CategoryData({
    required this.keywords,
    required this.icon,
  });
}
