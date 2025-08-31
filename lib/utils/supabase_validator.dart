import 'package:flutter/material.dart';
import '../config/supabase_config.dart';

class SupabaseConfigValidator {
  static bool validateConfig() {
    final issues = <String>[];
    
    // Check URL
    if (SupabaseConfig.supabaseUrl == 'YOUR_SUPABASE_PROJECT_URL_HERE' ||
        SupabaseConfig.supabaseUrl.isEmpty) {
      issues.add('❌ Supabase URL not configured');
    } else if (!SupabaseConfig.supabaseUrl.startsWith('https://') ||
               !SupabaseConfig.supabaseUrl.contains('.supabase.co')) {
      issues.add('❌ Invalid Supabase URL format');
    } else {
      debugPrint('✅ Supabase URL looks good');
    }
    
    // Check Anon Key
    if (SupabaseConfig.supabaseAnonKey == 'YOUR_SUPABASE_ANON_KEY_HERE' ||
        SupabaseConfig.supabaseAnonKey.isEmpty) {
      issues.add('❌ Supabase Anon Key not configured');
    } else if (!SupabaseConfig.supabaseAnonKey.startsWith('eyJ')) {
      issues.add('❌ Invalid Anon Key format (should start with "eyJ")');
    } else {
      debugPrint('✅ Supabase Anon Key looks good');
    }
    
    // Print results
    if (issues.isEmpty) {
      debugPrint('🎉 Supabase configuration is valid!');
      return true;
    } else {
      debugPrint('🚨 Configuration Issues Found:');
      for (final issue in issues) {
        debugPrint(issue);
      }
      debugPrint('\n📋 To fix:');
      debugPrint('1. Go to https://supabase.com');
      debugPrint('2. Create/select your project');
      debugPrint('3. Go to Settings > API');
      debugPrint('4. Copy URL and Anon Key to lib/config/supabase_config.dart');
      return false;
    }
  }
  
  static void showConfigStatus(BuildContext context) {
    final isValid = validateConfig();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isValid ? Icons.check_circle : Icons.error,
              color: isValid ? Colors.green : Colors.red,
            ),
            const SizedBox(width: 8),
            Text(isValid ? 'Configuration Valid' : 'Configuration Issues'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isValid) ...[
              const Text('✅ Supabase is properly configured!'),
              const SizedBox(height: 16),
              const Text('Your app is ready to use:'),
              const Text('• Real authentication'),
              const Text('• PostgreSQL database'),
              const Text('• Real-time updates'),
              const Text('• Smart suggestions'),
            ] else ...[
              const Text('❌ Please configure Supabase:'),
              const SizedBox(height: 16),
              const Text('1. Visit supabase.com'),
              const Text('2. Create a project'),
              const Text('3. Get your credentials'),
              const Text('4. Update lib/config/supabase_config.dart'),
              const SizedBox(height: 16),
              const Text('See SETUP_GUIDE.md for detailed steps.'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
