import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/expense_group.dart';

// Expense template model
class ExpenseTemplate {
  final String title;
  final String description;
  final ExpenseType type;

  ExpenseTemplate(this.title, this.description, this.type);
}

class SmartSuggestionsService {
  static final SmartSuggestionsService _instance = SmartSuggestionsService._internal();
  factory SmartSuggestionsService() => _instance;
  SmartSuggestionsService._internal();

  // Backend API configuration
  static const String _baseUrl = 'http://localhost:3000/api';
  
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
  };

  // Cache for templates
  final Map<String, List<ExpenseTemplate>> _cachedTemplates = {};

  /// Get expense templates from backend or cache
  Future<List<ExpenseTemplate>> getTemplates([String? category]) async {
    final cacheKey = category ?? 'all';
    
    if (_cachedTemplates.containsKey(cacheKey)) {
      return _cachedTemplates[cacheKey]!;
    }
    
    try {
      final queryParams = category != null ? '?category=$category' : '';
      final response = await http.get(
        Uri.parse('$_baseUrl/smart-suggestions/templates$queryParams'),
        headers: _headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          final List<dynamic> templatesData = data['data'];
          final templates = templatesData.map((template) {
            return ExpenseTemplate(
              template['title'] ?? '',
              template['description'] ?? '',
              ExpenseType.shared, // Default to shared
            );
          }).toList();
          
          _cachedTemplates[cacheKey] = templates;
          return templates;
        }
      }
      
      // Fallback to local templates
      return _getFallbackTemplates(category);
    } catch (e) {
      print('Error fetching templates: $e');
      return _getFallbackTemplates(category);
    }
  }

  /// Get smart amount suggestion from backend
  Future<Map<String, dynamic>?> getAmountSuggestion({
    required String title,
    String? category,
    String? groupId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/smart-suggestions/amount'),
        headers: _headers,
        body: jsonEncode({
          'title': title,
          if (category != null) 'category': category,
          if (groupId != null) 'groupId': groupId,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          return data['data'];
        }
      }
      
      return null;
    } catch (e) {
      print('Error getting amount suggestion: $e');
      return null;
    }
  }

  /// Detect category from expense title
  String? detectCategory(String title) {
    final titleLower = title.toLowerCase();
    
    // Food & Dining
    if (_containsAny(titleLower, ['restaurant', 'food', 'lunch', 'dinner', 'breakfast', 'cafe', 'coffee', 'pizza', 'burger', 'grocery', 'supermarket'])) {
      return 'Food';
    }
    
    // Transportation
    if (_containsAny(titleLower, ['uber', 'taxi', 'bus', 'train', 'flight', 'gas', 'petrol', 'parking', 'transport'])) {
      return 'Transportation';
    }
    
    // Entertainment
    if (_containsAny(titleLower, ['movie', 'cinema', 'game', 'party', 'concert', 'music', 'festival', 'show'])) {
      return 'Entertainment';
    }
    
    // Travel
    if (_containsAny(titleLower, ['hotel', 'booking', 'trip', 'vacation', 'travel', 'resort', 'airbnb'])) {
      return 'Travel';
    }
    
    // Utilities
    if (_containsAny(titleLower, ['electricity', 'water', 'gas', 'internet', 'phone', 'bill', 'utility', 'wifi'])) {
      return 'Utilities';
    }
    
    // Shopping
    if (_containsAny(titleLower, ['shopping', 'clothes', 'amazon', 'flipkart', 'store', 'mall', 'market'])) {
      return 'Shopping';
    }
    
    return null;
  }

  /// Check if text contains any of the keywords
  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }

  /// Fallback templates when backend is unavailable
  List<ExpenseTemplate> _getFallbackTemplates(String? category) {
    final allTemplates = [
      ExpenseTemplate('Restaurant Dinner', 'Group dinner at restaurant', ExpenseType.shared),
      ExpenseTemplate('Movie Night', 'Movie tickets and snacks', ExpenseType.shared),
      ExpenseTemplate('Grocery Shopping', 'Weekly grocery shopping', ExpenseType.shared),
      ExpenseTemplate('Uber Ride', 'Shared taxi fare', ExpenseType.shared),
      ExpenseTemplate('Electricity Bill', 'Monthly electricity bill', ExpenseType.shared),
      ExpenseTemplate('Coffee Run', 'Morning coffee', ExpenseType.specific),
      ExpenseTemplate('Gas Fill-up', 'Car fuel expense', ExpenseType.shared),
      ExpenseTemplate('Internet Bill', 'Monthly internet', ExpenseType.shared),
      ExpenseTemplate('Pizza Order', 'Pizza delivery', ExpenseType.shared),
      ExpenseTemplate('Parking Fee', 'Parking charges', ExpenseType.shared),
    ];
    
    if (category == null) return allTemplates;
    
    // Filter by category (simple matching)
    return allTemplates.where((template) {
      final title = template.title.toLowerCase();
      switch (category.toLowerCase()) {
        case 'food':
          return title.contains('restaurant') || title.contains('grocery') || title.contains('coffee') || title.contains('pizza');
        case 'transportation':
          return title.contains('uber') || title.contains('gas') || title.contains('parking');
        case 'utilities':
          return title.contains('electricity') || title.contains('internet');
        case 'entertainment':
          return title.contains('movie');
        default:
          return true;
      }
    }).toList();
  }

  /// Get smart suggestions for an expense
  Future<ExpenseSuggestion> getSmartSuggestions(String title, [String? category]) async {
    final detectedCategory = category ?? detectCategory(title);
    final templates = await getTemplates(detectedCategory);
    
    // Get amount suggestion
    final amountSuggestion = await getAmountSuggestion(
      title: title,
      category: detectedCategory,
    );
    
    // Find matching template
    final matchingTemplate = templates.firstWhere(
      (template) => template.title.toLowerCase().contains(title.toLowerCase().split(' ').first),
      orElse: () => templates.isNotEmpty ? templates.first : 
                   ExpenseTemplate(title, 'Custom expense', ExpenseType.shared),
    );
    
    return ExpenseSuggestion(
      suggestedTitle: matchingTemplate.title,
      suggestedCategory: detectedCategory ?? 'Other',
      suggestedAmount: amountSuggestion?['suggestedAmount']?.toDouble() ?? 0.0,
      suggestedType: matchingTemplate.type,
      templates: templates.take(5).toList(),
      amountRange: amountSuggestion != null ? 
        AmountRange(
          min: amountSuggestion['range']?['min']?.toDouble() ?? 0.0,
          max: amountSuggestion['range']?['max']?.toDouble() ?? 0.0,
          suggested: amountSuggestion['suggestedAmount']?.toDouble() ?? 0.0,
        ) : null,
    );
  }

  /// Get all available categories
  List<String> getCategories() {
    return ['Food', 'Transportation', 'Entertainment', 'Travel', 'Utilities', 'Shopping'];
  }

  /// Get category suggestions based on spending patterns
  List<String> getPopularCategories() {
    return ['Food', 'Transportation', 'Entertainment', 'Shopping', 'Utilities'];
  }

  /// Clear template cache
  void clearCache() {
    _cachedTemplates.clear();
  }

  // Legacy methods for backward compatibility
  
  /// Get smart title suggestions based on category and partial input
  Future<List<String>> getSmartTitleSuggestions(String? category, String partialTitle) async {
    final templates = await getTemplates(category);
    return templates
        .where((template) => template.title.toLowerCase().contains(partialTitle.toLowerCase()))
        .map((template) => template.title)
        .take(5)
        .toList();
  }

  /// Get popular descriptions for a category
  List<String> getPopularDescriptions(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
        return ['Team lunch', 'Office catering', 'Restaurant dinner', 'Coffee meeting'];
      case 'transportation':
        return ['Taxi to office', 'Gas for trip', 'Parking fees', 'Public transport'];
      case 'entertainment':
        return ['Movie tickets', 'Team outing', 'Concert tickets', 'Gaming night'];
      case 'travel':
        return ['Hotel booking', 'Flight tickets', 'Vacation expenses', 'Business trip'];
      case 'utilities':
        return ['Monthly bill', 'Electricity', 'Internet', 'Phone bill'];
      default:
        return ['Shared expense', 'Group purchase', 'Team activity', 'Office supplies'];
    }
  }

  /// Get amount range suggestions for a category
  AmountRange? getAmountRange(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
        return AmountRange(min: 200, max: 2000, suggested: 500);
      case 'transportation':
        return AmountRange(min: 50, max: 1000, suggested: 200);
      case 'entertainment':
        return AmountRange(min: 300, max: 3000, suggested: 800);
      case 'travel':
        return AmountRange(min: 1000, max: 20000, suggested: 5000);
      case 'utilities':
        return AmountRange(min: 500, max: 5000, suggested: 1500);
      default:
        return AmountRange(min: 100, max: 5000, suggested: 500);
    }
  }

  /// Get suggested expense type based on category and title
  ExpenseType getSuggestedType(String? category, String title) {
    final titleLower = title.toLowerCase();
    
    if (titleLower.contains('personal') || titleLower.contains('individual')) {
      return ExpenseType.personal;
    }
    
    if (titleLower.contains('specific') || titleLower.contains('direct')) {
      return ExpenseType.specific;
    }
    
    return ExpenseType.shared; // Default to shared
  }

  /// Get suggested amount based on category and group size
  double getSuggestedAmount(String? category, int groupSize) {
    final baseAmount = getAmountRange(category)?.suggested ?? 500;
    
    // Adjust based on group size
    if (groupSize <= 2) return baseAmount * 0.7;
    if (groupSize <= 4) return baseAmount;
    if (groupSize <= 6) return baseAmount * 1.3;
    return baseAmount * 1.5;
  }

  /// Get templates for a specific category
  Future<List<ExpenseTemplate>> getTemplatesForCategory(String? category) async {
    return await getTemplates(category);
  }
}

// Data models for suggestions
class ExpenseSuggestion {
  final String suggestedTitle;
  final String suggestedCategory;
  final double suggestedAmount;
  final ExpenseType suggestedType;
  final List<ExpenseTemplate> templates;
  final AmountRange? amountRange;

  ExpenseSuggestion({
    required this.suggestedTitle,
    required this.suggestedCategory,
    required this.suggestedAmount,
    required this.suggestedType,
    required this.templates,
    this.amountRange,
  });
}

class AmountRange {
  final double min;
  final double max;
  final double suggested;

  AmountRange({required this.min, required this.max, required this.suggested});
}
