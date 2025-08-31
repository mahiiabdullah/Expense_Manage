# 💰 Expense Tracker Flutter App

A modern Flutter expense tracking app with group sharing and real-time sync.

## ✨ Features
- User authentication & multi-factor security
- Group expense management & bill splitting  
- Real-time balance tracking
- Interactive charts & analytics
- Cross-platform (Web, Android, iOS)

## 🚀 Quick Start

**Try it live**: [https://your-app-url.vercel.app](https://your-app-url.vercel.app)

### Run Locally
```bash
git clone https://github.com/yourusername/expense-tracker-flutter.git
cd expense-tracker-flutter
flutter pub get
flutter run -d web-server --web-port 3000
```

### Setup Your Own Instance
1. Create free [Supabase](https://supabase.com) account
2. Run `supabase_schema.sql` in SQL Editor  
3. Update `lib/config/app_config.dart` with your credentials
4. Deploy to [Vercel](https://vercel.com) or [Netlify](https://netlify.com)

## 🛠️ Tech Stack
- **Frontend**: Flutter with Provider
- **Backend**: Supabase (PostgreSQL)
- **Auth**: Multi-factor authentication  
- **Deployment**: Web, Android, iOS

Built with ❤️ using Flutter & Supabase

## Features

- ✅ **Dashboard**: Overview of income, expenses, and net balance
- ✅ **Add Transactions**: Easy form to add income/expense transactions  
- ✅ **Transaction Management**: View, edit, and delete transactions
- ✅ **Group Management**: Organize transactions into customizable groups
- ✅ **Local Storage**: Data persisted using SQLite database
- ✅ **Modern UI**: Material Design 3 with light/dark theme support
- ✅ **Navigation**: Bottom navigation with proper routing
- ✅ **Charts & Analytics**: Interactive charts for expense visualization
- ✅ **Category Icons**: Smart category-specific icons and suggestions
- ✅ **Advanced Sorting**: Multi-criteria sorting and filtering
- ✅ **Swipe Gestures**: Intuitive swipe-to-delete functionality

## Architecture

- **State Management**: Provider pattern for reactive state management
- **Storage**: SharedPreferences for local data persistence
- **Navigation**: Go Router for declarative routing
- **UI Components**: Material Design 3 components
- **Theme**: Custom theming with consistent colors

## Project Structure

```
lib/
├── main.dart                 # App entry point with routing
├── models/                   # Data models
│   ├── transaction.dart      # Transaction model
│   ├── group.dart           # Group model
│   └── balance.dart         # Balance calculation model
├── providers/               # State management
│   └── expense_provider.dart # Main app state provider
├── screens/                 # UI screens
│   ├── dashboard_screen.dart    # Dashboard overview
│   ├── add_transaction_screen.dart # Add new transactions
│   ├── transactions_screen.dart    # Transaction list
│   ├── groups_screen.dart          # Group management
│   └── reports_screen.dart         # Reports (placeholder)
├── services/                # Business logic
│   └── database_service.dart # SQLite database operations
├── theme/                   # App theming
│   └── app_theme.dart      # Theme configuration
├── utils/                   # Utilities
│   └── app_utils.dart      # Helper functions
└── widgets/                 # Reusable widgets
    ├── app_layout.dart     # Common layout wrapper
    └── bottom_navigation.dart # Bottom navigation bar
```

## Getting Started

1. **Install Flutter**: Make sure Flutter SDK is installed and configured
2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the App**:
   ```bash
   flutter run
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
