import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/expense_group.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  // Supabase client instance
  SupabaseClient get client => Supabase.instance.client;
  
  // Auth helpers
  User? get currentUser => client.auth.currentUser;
  bool get isAuthenticated => currentUser != null;

  /// Initialize Supabase
  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  // Authentication Methods
  
  /// Register a new user
  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );
      
      // Create user profile
      if (response.user != null) {
        await _createUserProfile(response.user!, name);
      }
      
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Login user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Logout user
  Future<void> logout() async {
    await client.auth.signOut();
  }

  /// Get user profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (!isAuthenticated) return null;
    
    final response = await client
        .from('profiles')
        .select()
        .eq('id', currentUser!.id)
        .single();
    
    return response;
  }

  /// Create user profile
  Future<void> _createUserProfile(User user, String name) async {
    await client.from('profiles').insert({
      'id': user.id,
      'email': user.email,
      'name': name,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Group Management

  /// Get user's groups
  Future<List<Map<String, dynamic>>> getUserGroups() async {
    if (!isAuthenticated) return [];
    
    final response = await client
        .from('group_members')
        .select('''
          group_id,
          role,
          groups!inner(
            id,
            name,
            description,
            color,
            admin_id,
            created_at,
            updated_at,
            settings
          )
        ''')
        .eq('user_id', currentUser!.id);
    
    return response;
  }

  /// Create a new group
  Future<Map<String, dynamic>> createGroup({
    required String name,
    required String description,
    required String color,
  }) async {
    if (!isAuthenticated) throw Exception('User not authenticated');

    // Create group
    final groupResponse = await client.from('groups').insert({
      'name': name,
      'description': description,
      'color': color,
      'admin_id': currentUser!.id,
      'settings': {
        'auto_split': true,
        'allow_member_add_expenses': true,
        'require_approval_for_expenses': false,
        'default_currency': 'USD',
        'notifications_enabled': true,
      },
    }).select().single();

    // Add creator as admin member
    await client.from('group_members').insert({
      'group_id': groupResponse['id'],
      'user_id': currentUser!.id,
      'role': 'admin',
    });

    return groupResponse;
  }

  /// Add member to group
  Future<void> addGroupMember({
    required String groupId,
    required String email,
  }) async {
    // Find user by email
    final userResponse = await client
        .from('profiles')
        .select('id')
        .eq('email', email)
        .single();

    // Add to group
    await client.from('group_members').insert({
      'group_id': groupId,
      'user_id': userResponse['id'],
      'role': 'member',
    });
  }

  /// Get group expenses
  Future<List<Map<String, dynamic>>> getGroupExpenses(String groupId) async {
    final response = await client
        .from('expenses')
        .select('''
          *,
          profiles!expenses_added_by_fkey(name, email),
          expense_splits(
            user_id,
            amount,
            paid_amount,
            is_paid,
            profiles!expense_splits_user_id_fkey(name, email)
          )
        ''')
        .eq('group_id', groupId)
        .order('created_at', ascending: false);

    return response;
  }

  /// Add expense
  Future<Map<String, dynamic>> addExpense({
    required String groupId,
    required String title,
    String? description,
    required double amount,
    required String category,
    required ExpenseType type,
    required List<Map<String, dynamic>> splits,
  }) async {
    if (!isAuthenticated) throw Exception('User not authenticated');

    // Create expense
    final expenseResponse = await client.from('expenses').insert({
      'group_id': groupId,
      'added_by': currentUser!.id,
      'title': title,
      'description': description,
      'amount': amount,
      'category': category,
      'type': type.toString().split('.').last,
      'date': DateTime.now().toIso8601String(),
    }).select().single();

    // Add splits
    final splitInserts = splits.map((split) => {
      'expense_id': expenseResponse['id'],
      'user_id': split['user_id'],
      'amount': split['amount'],
      'paid_amount': split['paid_amount'] ?? 0.0,
      'is_paid': split['is_paid'] ?? false,
    }).toList();

    await client.from('expense_splits').insert(splitInserts);

    return expenseResponse;
  }

  // Smart Suggestions

  /// Get expense templates
  Future<List<Map<String, dynamic>>> getExpenseTemplates([String? category]) async {
    var query = client.from('expense_templates').select();
    
    if (category != null) {
      query = query.eq('category', category);
    }
    
    final response = await query.order('usage_count', ascending: false).limit(10);
    return response;
  }

  /// Get amount suggestions
  Future<Map<String, dynamic>?> getAmountSuggestion({
    required String title,
    String? category,
    String? groupId,
  }) async {
    // This would typically involve ML/analytics
    // For now, return category-based suggestions
    
    final categoryAmounts = {
      'food': {'min': 200.0, 'max': 2000.0, 'suggested': 500.0},
      'transportation': {'min': 50.0, 'max': 1000.0, 'suggested': 200.0},
      'entertainment': {'min': 300.0, 'max': 3000.0, 'suggested': 800.0},
      'travel': {'min': 1000.0, 'max': 20000.0, 'suggested': 5000.0},
      'utilities': {'min': 500.0, 'max': 5000.0, 'suggested': 1500.0},
    };

    return categoryAmounts[category?.toLowerCase()] ?? 
           {'min': 100.0, 'max': 5000.0, 'suggested': 500.0};
  }

  /// Update template usage
  Future<void> updateTemplateUsage(String templateId) async {
    await client.rpc('increment_template_usage', params: {'template_id': templateId});
  }

  // Notifications

  /// Get user notifications
  Future<List<Map<String, dynamic>>> getNotifications() async {
    if (!isAuthenticated) return [];
    
    final response = await client
        .from('notifications')
        .select()
        .eq('user_id', currentUser!.id)
        .order('created_at', ascending: false)
        .limit(50);

    return response;
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    await client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  // Real-time subscriptions

  /// Subscribe to group changes
  RealtimeChannel subscribeToGroup(String groupId, Function(Map<String, dynamic>) onUpdate) {
    return client
        .channel('group_$groupId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'expenses',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'group_id',
            value: groupId,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }

  /// Subscribe to notifications
  RealtimeChannel subscribeToNotifications(Function(Map<String, dynamic>) onNotification) {
    if (!isAuthenticated) throw Exception('User not authenticated');
    
    return client
        .channel('notifications_${currentUser!.id}')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: currentUser!.id,
          ),
          callback: (payload) => onNotification(payload.newRecord),
        )
        .subscribe();
  }
}
