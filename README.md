# 💰 Expense Tracker Flutter App

A modern, feature-rich expense tracking application built with Flutter and Supabase backend. Perfect for individuals and groups to manage shared expenses, split bills, and track financial balances.

## ✨ Features

### 🏠 Core Functionality
- **User Authentication** - Secure login/signup with email verification
- **Group Management** - Create and manage expense groups with members
- **Expense Tracking** - Add, edit, and categorize expenses with smart templates
- **Smart Bill Splitting** - Automatic and custom expense splitting between group members
- **Balance Calculations** - Real-time balance tracking between users
- **Payment Tracking** - Mark expenses as paid/unpaid with payment history
- **Notifications** - In-app notifications for expenses, payments, and group activities

### 🔐 Security Features
- **Row Level Security (RLS)** - Database-level access control
- **Multi-Factor Authentication (MFA)** - TOTP, SMS, WebAuthn support
- **Leaked Password Protection** - Prevents compromised passwords
- **Secure Views & Functions** - Hardened database operations

### 📱 User Experience
- **Responsive Design** - Works seamlessly on mobile, tablet, and desktop
- **Dark/Light Theme** - Automatic theme switching with system preferences
- **Real-time Updates** - Live expense and balance updates across devices
- **Smart Templates** - Expense suggestions based on usage patterns
- **Interactive Charts** - Visual expense analytics with fl_chart

## 🎯 Architecture

- **Backend**: Supabase (PostgreSQL + Auth + Real-time)
- **State Management**: Provider pattern for reactive state management
- **Storage**: Supabase database with local caching
- **Navigation**: Go Router for declarative routing
- **UI Components**: Material Design 3 components with custom theming
- **Authentication**: Supabase Auth with MFA support

## 🚀 Quick Start

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.24.5 or higher)
- [Git](https://git-scm.com/downloads)
- A [Supabase](https://supabase.com) account (free tier available)

### 1. Clone & Setup
```bash
git clone https://github.com/yourusername/expense-tracker-flutter.git
cd expense-tracker-flutter
flutter pub get
```

### 2. Set Up Supabase Backend

#### Create Supabase Project
1. Go to [Supabase](https://supabase.com) and create a new project
2. Note your Project URL and Anon Key from Settings → API

#### Configure Database
1. Go to SQL Editor in your Supabase dashboard
2. Copy the contents of `supabase_schema.sql` and run it
3. Copy the contents of `supabase_security_fix.sql` and run it

#### Configure Authentication
1. Go to Authentication → Settings in Supabase dashboard
2. Enable email confirmations
3. Enable leaked password protection
4. Enable MFA options (TOTP recommended)

### 3. Configure Environment

Update `lib/services/supabase_service.dart` with your credentials:
```dart
class SupabaseService {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
  // ... rest of the configuration
}
```

### 4. Run the App

#### Web Development:
```bash
flutter run -d web-server --web-port 3000
```

#### Mobile Development:
```bash
flutter run    # Auto-detects connected device
```

#### Production Build:
```bash
flutter build web          # Web
flutter build apk          # Android
flutter build ios          # iOS (macOS only)
```

## Dependencies

- `provider` - State management
- `shared_preferences` - Local storage
- `go_router` - Navigation
- `lucide_icons` - Modern icon set
- `intl` - Internationalization and formatting
- `uuid` - Generate unique IDs
- `flutter_colorpicker` - Color picker for groups

## Features in Detail

### Dashboard
- Summary cards showing total income, expenses, and net balance
- Groups overview with individual balances
- Recent transactions list with quick navigation

### Add Transaction
- Transaction type toggle (Income/Expense)
- Amount input with validation
- Group selection dropdown
- Optional category and notes
- Date picker for transaction date

### Transactions
- Complete transaction history
- Filter and sort capabilities
- Transaction details dialog
- Delete functionality with confirmation

### Groups
- Create, edit, and delete groups
- Custom colors for visual organization
- Balance tracking per group
- Group-based transaction filtering

### Data Persistence
- All data stored locally using SQLite database
- Automatic state restoration on app restart
- No internet connection required

## Development

This Flutter app is built with modern Flutter architecture patterns, utilizing Provider for state management and following Material Design 3 guidelines for a consistent user experience.

## Future Enhancements

- [ ] Data export functionality
- [ ] Category management improvements
- [ ] Multi-currency support
- [ ] Recurring transactions
- [ ] Backup/restore functionality
- [ ] Multi-currency support
