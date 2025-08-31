// Supabase Configuration
// 🚀 SETUP INSTRUCTIONS:
// 1. Go to https://supabase.com and create a free account
// 2. Create a new project
// 3. Go to Settings > API
// 4. Copy your Project URL and Anon Key
// 5. Replace the values below

class SupabaseConfig {
  // 🔗 Replace with your Supabase Project URL
  // Example: 'https://abcdefghijklmnop.supabase.co'
  static const String supabaseUrl = 'https://romyemzsxfdpxiarwuru.supabase.co';
  
  // 🔑 Replace with your Supabase Anon Key  
  // Example: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJvbXllbXpzeGZkcHhpYXJ3dXJ1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY2NzQyMDgsImV4cCI6MjA3MjI1MDIwOH0.nRlfdkkqhSkCqRketUt0cTI7FQxfTH_WFrw1cJwvLBQ';
  
  // ✅ Database table names (these are created automatically)
  static const String profilesTable = 'profiles';
  static const String groupsTable = 'groups';
  static const String groupMembersTable = 'group_members';
  static const String expensesTable = 'expenses';
  static const String expenseSplitsTable = 'expense_splits';
  static const String notificationsTable = 'notifications';
  static const String expenseTemplatesTable = 'expense_templates';
  
  // 🔒 Security policies (automatically implemented)
  static const Map<String, String> policies = {
    'profiles': 'Users can view and update their own profile',
    'groups': 'Users can view groups they are members of',
    'expenses': 'Users can view/add expenses for groups they belong to',
    'notifications': 'Users can view their own notifications',
  };
  
  // 🚨 IMPORTANT: Don't commit real credentials to version control!
  // For production, use environment variables or secure config files
}
