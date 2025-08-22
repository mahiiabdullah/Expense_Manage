import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/expense_group.dart';

class SmartSuggestionsService {
  static final SmartSuggestionsService _instance = SmartSuggestionsService._internal();
  factory SmartSuggestionsService() => _instance;
  SmartSuggestionsService._internal();

  // Backend API configuration
  static const String _baseUrl = 'http://10.0.2.2:3000/api';
  
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
  };

  // Cache for templates
  final Map<String, List<ExpenseTemplate>> _cachedTemplates = {};
    'Food': [
      ExpenseTemplate('Grocery Shopping', 'Weekly groceries', ExpenseType.shared),
      ExpenseTemplate('Restaurant Dinner', 'Group dinner', ExpenseType.shared),
      ExpenseTemplate('Coffee Run', 'Morning coffee', ExpenseType.specific),
      ExpenseTemplate('Pizza Order', 'Pizza delivery', ExpenseType.shared),
      ExpenseTemplate('Lunch Meeting', 'Business lunch', ExpenseType.specific),
    ],
    'Transportation': [
      ExpenseTemplate('Uber Ride', 'Shared ride', ExpenseType.shared),
      ExpenseTemplate('Gas Fill-up', 'Car fuel', ExpenseType.shared),
      ExpenseTemplate('Parking Fee', 'Parking charges', ExpenseType.shared),
      ExpenseTemplate('Bus Tickets', 'Public transport', ExpenseType.specific),
      ExpenseTemplate('Flight Booking', 'Air travel', ExpenseType.specific),
    ],
    'Utilities': [
      ExpenseTemplate('Electricity Bill', 'Monthly electricity', ExpenseType.shared),
      ExpenseTemplate('Internet Bill', 'Monthly internet', ExpenseType.shared),
      ExpenseTemplate('Water Bill', 'Monthly water', ExpenseType.shared),
      ExpenseTemplate('Gas Bill', 'Monthly gas', ExpenseType.shared),
    ],
    'Entertainment': [
      ExpenseTemplate('Movie Tickets', 'Cinema tickets', ExpenseType.shared),
      ExpenseTemplate('Concert Tickets', 'Live music event', ExpenseType.specific),
      ExpenseTemplate('Streaming Service', 'Monthly subscription', ExpenseType.shared),
      ExpenseTemplate('Game Night', 'Board games & snacks', ExpenseType.shared),
    ],
    'Travel': [
      ExpenseTemplate('Hotel Booking', 'Accommodation', ExpenseType.shared),
      ExpenseTemplate('Car Rental', 'Rental vehicle', ExpenseType.shared),
      ExpenseTemplate('Tour Guide', 'Guided tour', ExpenseType.shared),
      ExpenseTemplate('Travel Insurance', 'Trip insurance', ExpenseType.specific),
    ],
    'Shopping': [
      ExpenseTemplate('Household Items', 'Cleaning supplies, etc.', ExpenseType.shared),
      ExpenseTemplate('Office Supplies', 'Work materials', ExpenseType.specific),
      ExpenseTemplate('Party Supplies', 'Decorations & items', ExpenseType.shared),
    ],
  };

  // Smart amount suggestions based on category and group size
  final Map<String, AmountRange> _categoryAmountRanges = {
    'Food': AmountRange(5, 200),
    'Transportation': AmountRange(3, 150),
    'Utilities': AmountRange(20, 300),
    'Entertainment': AmountRange(10, 100),
    'Travel': AmountRange(50, 1000),
    'Shopping': AmountRange(10, 500),
    'Healthcare': AmountRange(20, 500),
    'Other': AmountRange(1, 1000),
  };

  List<ExpenseTemplate> getTemplatesForCategory(String category) {
    return _categoryTemplates[category] ?? [];
  }

  List<String> getSmartTitleSuggestions(String category, String partial) {
    final templates = getTemplatesForCategory(category);
    return templates
        .where((template) => 
            template.title.toLowerCase().contains(partial.toLowerCase()))
        .map((template) => template.title)
        .toList();
  }

  AmountRange getAmountRangeForCategory(String category) {
    return _categoryAmountRanges[category] ?? AmountRange(1, 1000);
  }

  double getSuggestedAmount(String category, int groupSize) {
    final range = getAmountRangeForCategory(category);
    
    // Smart amount calculation based on group size and category
    switch (category) {
      case 'Food':
        return (15 * groupSize).clamp(range.min, range.max).toDouble();
      case 'Transportation':
        return (10 * groupSize).clamp(range.min, range.max).toDouble();
      case 'Utilities':
        return (30 + (10 * groupSize)).clamp(range.min, range.max).toDouble();
      case 'Entertainment':
        return (12 * groupSize).clamp(range.min, range.max).toDouble();
      default:
        return ((range.min + range.max) / 2);
    }
  }

  ExpenseType getSuggestedType(String category, String title) {
    final lowerTitle = title.toLowerCase();
    
    // Smart type suggestions based on keywords
    if (lowerTitle.contains('personal') || 
        lowerTitle.contains('individual') ||
        lowerTitle.contains('my ')) {
      return ExpenseType.personal;
    }
    
    if (lowerTitle.contains('some of us') ||
        lowerTitle.contains('few people') ||
        lowerTitle.contains('select')) {
      return ExpenseType.specific;
    }
    
    // Default to shared for most common categories
    if (['Food', 'Utilities', 'Transportation'].contains(category)) {
      return ExpenseType.shared;
    }
    
    return ExpenseType.shared;
  }

  List<String> getPopularDescriptions(String category) {
    switch (category) {
      case 'Food':
        return [
          'Weekly grocery shopping',
          'Group dinner at restaurant',
          'Office lunch order',
          'Weekend BBQ supplies',
          'Breakfast items',
        ];
      case 'Transportation':
        return [
          'Shared Uber ride',
          'Gas for road trip',
          'Parking at venue',
          'Public transport passes',
          'Airport shuttle',
        ];
      case 'Utilities':
        return [
          'Monthly electricity bill',
          'Internet service charge',
          'Water usage fee',
          'Heating/cooling costs',
        ];
      default:
        return [
          'Shared expense for the group',
          'Common purchase',
          'Group activity cost',
        ];
    }
  }
  
  // Get smart amount suggestions based on category
  AmountRange getAmountRange(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return AmountRange.withSuggested(50, 500, 200);
      case 'transportation':
        return AmountRange.withSuggested(20, 200, 80);
      case 'entertainment':
        return AmountRange.withSuggested(100, 800, 300);
      case 'shopping':
        return AmountRange.withSuggested(200, 2000, 800);
      case 'utilities':
        return AmountRange.withSuggested(500, 3000, 1200);
      case 'healthcare':
        return AmountRange.withSuggested(300, 5000, 1500);
      case 'travel':
        return AmountRange.withSuggested(1000, 10000, 3000);
      default:
        return AmountRange.withSuggested(50, 1000, 300);
    }
  }
}

class ExpenseTemplate {
  final String title;
  final String description;
  final ExpenseType suggestedType;

  ExpenseTemplate(this.title, this.description, this.suggestedType);
}

class AmountRange {
  final double min;
  final double max;
  final double suggested;

  AmountRange(this.min, this.max) : suggested = (min + max) / 2;

  AmountRange.withSuggested(this.min, this.max, this.suggested);
}
