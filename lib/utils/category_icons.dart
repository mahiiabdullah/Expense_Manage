import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class CategoryIcons {
  static final Map<String, IconData> _categoryIcons = {
    // Food & Dining
    'food': LucideIcons.utensils,
    'restaurant': LucideIcons.utensils,
    'dining': LucideIcons.utensils,
    'groceries': LucideIcons.shoppingCart,
    'grocery': LucideIcons.shoppingCart,
    'supermarket': LucideIcons.shoppingCart,
    'coffee': LucideIcons.coffee,
    'lunch': LucideIcons.utensils,
    'dinner': LucideIcons.utensils,
    'breakfast': LucideIcons.utensils,
    'snacks': LucideIcons.cookie,
    
    // Transportation
    'transport': LucideIcons.car,
    'transportation': LucideIcons.car,
    'car': LucideIcons.car,
    'fuel': LucideIcons.fuel,
    'gas': LucideIcons.fuel,
    'parking': LucideIcons.mapPin,
    'taxi': LucideIcons.car,
    'uber': LucideIcons.car,
    'bus': LucideIcons.bus,
    'train': LucideIcons.train,
    'flight': LucideIcons.plane,
    'bike': LucideIcons.bike,
    
    // Entertainment
    'entertainment': LucideIcons.film,
    'movie': LucideIcons.film,
    'cinema': LucideIcons.film,
    'music': LucideIcons.music,
    'concert': LucideIcons.music,
    'games': LucideIcons.gamepad2,
    'gaming': LucideIcons.gamepad2,
    'sports': LucideIcons.trophy,
    'gym': LucideIcons.dumbbell,
    'fitness': LucideIcons.dumbbell,
    'books': LucideIcons.book,
    'reading': LucideIcons.book,
    
    // Shopping
    'shopping': LucideIcons.shoppingBag,
    'clothes': LucideIcons.shirt,
    'clothing': LucideIcons.shirt,
    'shoes': LucideIcons.footprints,
    'electronics': LucideIcons.smartphone,
    'gadgets': LucideIcons.smartphone,
    'computer': LucideIcons.laptop,
    'phone': LucideIcons.smartphone,
    
    // Health & Medical
    'health': LucideIcons.heart,
    'medical': LucideIcons.stethoscope,
    'doctor': LucideIcons.stethoscope,
    'pharmacy': LucideIcons.pill,
    'medicine': LucideIcons.pill,
    'hospital': LucideIcons.cross,
    'dental': LucideIcons.smile,
    
    // Bills & Utilities
    'bills': LucideIcons.receipt,
    'utilities': LucideIcons.zap,
    'electricity': LucideIcons.zap,
    'water': LucideIcons.droplets,
    'internet': LucideIcons.wifi,
    'phone bill': LucideIcons.smartphone,
    'rent': LucideIcons.home,
    'mortgage': LucideIcons.home,
    'insurance': LucideIcons.shield,
    
    // Education
    'education': LucideIcons.graduationCap,
    'school': LucideIcons.school,
    'university': LucideIcons.graduationCap,
    'course': LucideIcons.bookOpen,
    'training': LucideIcons.bookOpen,
    'tuition': LucideIcons.graduationCap,
    
    // Work & Business
    'work': LucideIcons.briefcase,
    'business': LucideIcons.briefcase,
    'office': LucideIcons.building,
    'meeting': LucideIcons.users,
    'supplies': LucideIcons.package,
    'equipment': LucideIcons.wrench,
    
    // Travel
    'travel': LucideIcons.mapPin,
    'vacation': LucideIcons.palmtree,
    'holiday': LucideIcons.palmtree,
    'hotel': LucideIcons.bed,
    'accommodation': LucideIcons.bed,
    'sightseeing': LucideIcons.camera,
    
    // Personal Care
    'personal care': LucideIcons.user,
    'haircut': LucideIcons.scissors,
    'beauty': LucideIcons.sparkles,
    'spa': LucideIcons.sparkles,
    'skincare': LucideIcons.sparkles,
    
    // Income Categories
    'salary': LucideIcons.banknote,
    'wage': LucideIcons.banknote,
    'bonus': LucideIcons.gift,
    'freelance': LucideIcons.laptop,
    'investment': LucideIcons.trendingUp,
    'dividend': LucideIcons.trendingUp,
    'interest': LucideIcons.percent,
    'gift': LucideIcons.gift,
    'refund': LucideIcons.rotateCcw,
    
    // Default categories
    'other': LucideIcons.moreHorizontal,
    'miscellaneous': LucideIcons.moreHorizontal,
    'uncategorized': LucideIcons.helpCircle,
  };

  static IconData getIcon(String? category) {
    if (category == null || category.isEmpty) {
      return LucideIcons.helpCircle;
    }

    final normalizedCategory = category.toLowerCase().trim();
    
    // Direct match
    if (_categoryIcons.containsKey(normalizedCategory)) {
      return _categoryIcons[normalizedCategory]!;
    }

    // Partial match - find if category contains any key
    for (final entry in _categoryIcons.entries) {
      if (normalizedCategory.contains(entry.key) || entry.key.contains(normalizedCategory)) {
        return entry.value;
      }
    }

    // Default icon for unknown categories
    return LucideIcons.tag;
  }

  static Color getCategoryColor(String? category, bool isIncome) {
    if (isIncome) {
      return const Color(0xFF10B981); // Green for income
    }

    if (category == null || category.isEmpty) {
      return const Color(0xFF6B7280); // Gray for uncategorized
    }

    final normalizedCategory = category.toLowerCase().trim();
    
    // Color mapping based on category type
    final categoryColors = {
      // Food - Orange/Red tones
      'food': const Color(0xFFFF6B35),
      'restaurant': const Color(0xFFFF6B35),
      'groceries': const Color(0xFFFF8C42),
      
      // Transport - Blue tones
      'transport': const Color(0xFF3B82F6),
      'car': const Color(0xFF2563EB),
      'fuel': const Color(0xFF1D4ED8),
      
      // Entertainment - Purple tones
      'entertainment': const Color(0xFF8B5CF6),
      'movie': const Color(0xFF7C3AED),
      'music': const Color(0xFF6D28D9),
      
      // Shopping - Pink tones
      'shopping': const Color(0xFFEC4899),
      'clothes': const Color(0xFFDB2777),
      'electronics': const Color(0xFFBE185D),
      
      // Health - Red tones
      'health': const Color(0xFFEF4444),
      'medical': const Color(0xFFDC2626),
      
      // Bills - Yellow/Orange tones
      'bills': const Color(0xFFF59E0B),
      'utilities': const Color(0xFFEAB308),
      'rent': const Color(0xFFD97706),
      
      // Education - Indigo tones
      'education': const Color(0xFF6366F1),
      'school': const Color(0xFF4F46E5),
      
      // Work - Teal tones
      'work': const Color(0xFF14B8A6),
      'business': const Color(0xFF0D9488),
      
      // Travel - Green tones
      'travel': const Color(0xFF059669),
      'vacation': const Color(0xFF047857),
    };

    // Direct match
    if (categoryColors.containsKey(normalizedCategory)) {
      return categoryColors[normalizedCategory]!;
    }

    // Partial match
    for (final entry in categoryColors.entries) {
      if (normalizedCategory.contains(entry.key) || entry.key.contains(normalizedCategory)) {
        return entry.value;
      }
    }

    // Default expense color
    return const Color(0xFFEF4444);
  }

  static List<String> getSuggestedCategories(bool isIncome) {
    if (isIncome) {
      return [
        'Salary',
        'Freelance',
        'Investment',
        'Bonus',
        'Gift',
        'Dividend',
        'Interest',
        'Refund',
        'Other Income',
      ];
    } else {
      return [
        'Food',
        'Transport',
        'Entertainment',
        'Shopping',
        'Bills',
        'Health',
        'Education',
        'Travel',
        'Personal Care',
        'Groceries',
        'Utilities',
        'Rent',
        'Insurance',
        'Other',
      ];
    }
  }
}
