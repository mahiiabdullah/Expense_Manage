import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'providers/expense_provider.dart';
import 'providers/group_provider.dart';
import 'providers/supabase_provider.dart';
import 'services/auth_service.dart';
import 'services/theme_service.dart';
import 'services/supabase_service.dart';
import 'config/supabase_config.dart';
import 'utils/supabase_validator.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_transaction_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/group_dashboard_screen.dart';
import 'screens/group_detail_screen.dart';
import 'screens/group_add_expense_screen.dart';
import 'screens/config_status_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Validate Supabase configuration
  if (!SupabaseConfigValidator.validateConfig()) {
    print('🚨 Supabase not configured! Please see SETUP_GUIDE.md');
  }
  
  // Initialize Supabase
  try {
    await SupabaseService.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
    print('✅ Supabase initialized successfully');
  } catch (e) {
    print('❌ Supabase initialization failed: $e');
    print('📖 Please check SETUP_GUIDE.md for configuration steps');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeService()),
        ChangeNotifierProvider(create: (context) => AuthService()),
        ChangeNotifierProvider(create: (context) => ExpenseProvider()),
        ChangeNotifierProvider(create: (context) => GroupProvider()),
        ChangeNotifierProvider(create: (context) => SupabaseProvider()),
      ],
      child: Consumer3<AuthService, ThemeService, SupabaseProvider>(
        builder: (context, authService, themeService, supabaseProvider, child) {
          if (themeService.isLoading || authService.isLoading || supabaseProvider.isLoading) {
            return MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.light, // Start in light mode while loading
              home: const Scaffold(
                body: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            );
          }
          
          return MaterialApp.router(
            title: 'Expense Tracker',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.materialThemeMode,
            routerConfig: _buildRouter(authService, supabaseProvider),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

GoRouter _buildRouter(AuthService authService, SupabaseProvider supabaseProvider) {
  return GoRouter(
    redirect: (context, state) {
      final isLoading = authService.isLoading || supabaseProvider.isLoading;
      final isLoggedIn = authService.isLoggedIn || supabaseProvider.isAuthenticated;
      final isLoginPage = state.matchedLocation == '/login';
      final isRegisterPage = state.matchedLocation == '/register';

      // Show loading while checking auth state
      if (isLoading) return null;

      // Redirect to login if not logged in and not on login/register pages
      if (!isLoggedIn && !isLoginPage && !isRegisterPage) return '/login';

      // Redirect to dashboard if logged in and on auth pages
      if (isLoggedIn && (isLoginPage || isRegisterPage)) return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/add',
        builder: (context, state) => const AddTransactionScreen(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/groups',
        builder: (context, state) => const GroupsScreen(),
      ),
      GoRoute(
        path: '/group-dashboard',
        builder: (context, state) => const GroupDashboardScreen(),
      ),
      GoRoute(
        path: '/group-detail/:groupId',
        builder: (context, state) => GroupDetailScreen(
          groupId: state.pathParameters['groupId']!,
        ),
      ),
      GoRoute(
        path: '/group-add-expense/:groupId',
        builder: (context, state) => GroupAddExpenseScreen(
          groupId: state.pathParameters['groupId']!,
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/config-status',
        builder: (context, state) => const ConfigStatusScreen(),
      ),
    ],
  );
}

final _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/add',
      builder: (context, state) => const AddTransactionScreen(),
    ),
    GoRoute(
      path: '/transactions',
      builder: (context, state) => const TransactionsScreen(),
    ),
    GoRoute(
      path: '/reports',
      builder: (context, state) => const ReportsScreen(),
    ),
    GoRoute(
      path: '/groups',
      builder: (context, state) => const GroupsScreen(),
    ),
  ],
);
