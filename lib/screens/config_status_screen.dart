import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../utils/supabase_validator.dart';

class ConfigStatusScreen extends StatelessWidget {
  const ConfigStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isConfigured = SupabaseConfig.supabaseUrl != 'YOUR_SUPABASE_PROJECT_URL_HERE' &&
                        SupabaseConfig.supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY_HERE';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Status'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isConfigured ? Colors.green.shade50 : Colors.red.shade50,
                border: Border.all(
                  color: isConfigured ? Colors.green : Colors.red,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    isConfigured ? Icons.check_circle : Icons.error,
                    color: isConfigured ? Colors.green : Colors.red,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isConfigured ? 'Supabase Configured!' : 'Setup Required',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isConfigured ? Colors.green.shade800 : Colors.red.shade800,
                          ),
                        ),
                        Text(
                          isConfigured 
                            ? 'Your app is ready to use with Supabase backend'
                            : 'Please configure Supabase to enable all features',
                          style: TextStyle(
                            color: isConfigured ? Colors.green.shade700 : Colors.red.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Configuration Details
            const Text(
              'Configuration Details:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            _buildConfigItem(
              'Project URL',
              SupabaseConfig.supabaseUrl,
              SupabaseConfig.supabaseUrl != 'YOUR_SUPABASE_PROJECT_URL_HERE',
            ),
            
            _buildConfigItem(
              'Anon Key',
              SupabaseConfig.supabaseAnonKey.length > 20 
                ? '${SupabaseConfig.supabaseAnonKey.substring(0, 20)}...'
                : SupabaseConfig.supabaseAnonKey,
              SupabaseConfig.supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY_HERE',
            ),
            
            const SizedBox(height: 32),
            
            // Setup Instructions
            if (!isConfigured) ...[
              const Text(
                'Setup Instructions:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '1. Create Supabase Account',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('• Go to https://supabase.com'),
                    Text('• Sign up for free account'),
                    SizedBox(height: 8),
                    
                    Text(
                      '2. Create New Project',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('• Click "New project"'),
                    Text('• Name: expense-tracker'),
                    Text('• Wait for setup to complete'),
                    SizedBox(height: 8),
                    
                    Text(
                      '3. Get Credentials',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('• Go to Settings > API'),
                    Text('• Copy Project URL and Anon Key'),
                    SizedBox(height: 8),
                    
                    Text(
                      '4. Update Configuration',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('• Edit lib/config/supabase_config.dart'),
                    Text('• Replace placeholder values'),
                    SizedBox(height: 8),
                    
                    Text(
                      '5. Setup Database',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text('• Run SQL from database/supabase_schema.sql'),
                    Text('• Restart the app'),
                  ],
                ),
              ),
            ] else ...[
              // Features Available
              const Text(
                'Features Available:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildFeatureItem('🔐', 'Secure Authentication', 'Real user accounts with JWT tokens'),
              _buildFeatureItem('🗄️', 'PostgreSQL Database', 'Robust, scalable data storage'),
              _buildFeatureItem('⚡', 'Real-time Updates', 'Live expense updates across devices'),
              _buildFeatureItem('🧠', 'Smart Suggestions', 'AI-powered expense templates'),
              _buildFeatureItem('👥', 'Group Collaboration', 'Multi-user expense sharing'),
              _buildFeatureItem('🔒', 'Enterprise Security', 'Row Level Security policies'),
            ],
            
            const Spacer(),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => SupabaseConfigValidator.showConfigStatus(context),
                    child: const Text('Check Configuration'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(isConfigured ? 'Start Using App' : 'Close'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildConfigItem(String label, String value, bool isConfigured) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isConfigured ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isConfigured ? Colors.green : Colors.grey,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  value,
                  style: TextStyle(
                    color: isConfigured ? Colors.black87 : Colors.grey,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFeatureItem(String icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
