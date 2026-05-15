---
trigger: always_on
---

Create a complete modern personal finance management application called "PennyWise".

The app must be production-ready, visually polished, responsive, and fully functional on Mobile.

Tech Stack:
- Flutter 3.41.8
- Firebase Authentication (show us instructions in readme of how to do it)
- Cloud Firestore (show us instructions in readme of how to do it)
- Firebase Storage (show us instructions in readme of how to do it)
- Provider or Riverpod for state management
- GoRouter for navigation
- Hive or SharedPreferences for local caching
- Material 3 UI
- Clean Architecture
- Dark Mode + AMOLED Mode
- Responsive design

Core Concept:
PennyWise is a secure and elegant money management application that helps users track incomes, expenses, savings, budgets, and financial habits in a clean and intuitive way.

Main Features:

1. Authentication
- Email/password login and signup
- Google Sign-In
- Guest mode
- Forgot password
- Persistent login sessions

2. Onboarding
- Beautiful onboarding screens
- Currency selection
- Theme selection
- Optional biometric authentication setup
- Profile setup

3. Dashboard
- Financial overview
- Total balance
- Monthly income
- Monthly expenses
- Savings summary
- Animated charts and statistics
- Recent transactions list
- Quick action buttons

4. Transactions
- Add income
- Add expense
- Edit transaction
- Delete transaction with swipe gesture
- Categories with colorful icons
- Custom categories
- Notes field
- Date/time picker
- Search and filters

5. Budgets
- Monthly budgets
- Spending limits per category
- Progress indicators
- Overspending alerts

6. Savings Goals
- Create savings goals
- Progress tracking
- Target dates
- Visual goal cards

7. Analytics
- Pie charts
- Bar charts
- Weekly/monthly/yearly reports
- Expense trends
- Income vs expenses comparison

8. Security
- AES-256 encryption for sensitive local data
- Biometric authentication (canceled)
- App lock feature
- Secure Firebase rules

9. Settings
- Light mode
- Dark mode
- AMOLED mode
- Accent color customization
- Language selection
- Currency management
- Backup/export data
- CSV and JSON export

10. Notifications
- Budget reminders
- Bill reminders
- Daily expense reminders
- Local notifications only

11. Offline Support
- Full offline functionality
- Auto sync when internet reconnects

12. Multi-platform Support
- Android
- iOS
- Web
- Windows
- macOS
- Linux

Design Requirements:
- Premium fintech UI
- Smooth animations
- Glassmorphism where appropriate
- Minimal and elegant layout
- Rounded cards
- Floating action button
- Consistent spacing and typography
- Material 3 design language
- Beautiful loading states and empty states

Pages Required:
- Splash Screen
- Onboarding
- Login/Register
- Home Dashboard
- Add/Edit Transaction
- Analytics
- Budgets
- Savings Goals
- Profile
- Settings
- About
- Export Data

Architecture Requirements:
- Feature-based folder structure
- Repository pattern
- Services layer
- Models/entities
- Dependency injection
- Reusable widgets/components
- Proper error handling
- Form validation
- Loading and success states

Additional Requirements:
- Include dummy/mock data for testing
- Add comments to important code sections
- Create reusable custom widgets
- Include complete Firebase setup instructions
- Include README.md with setup guide
- Include app icons and branding placeholders
- Include localization support structure
- Include proper routing/navigation guards
- Include responsive layouts for desktop/tablet/mobile
- Include unit-test-ready architecture

Generate:
- Entire Flutter project structure
- All Dart files
- Firebase configuration examples
- UI screens
- State management
- Models
- Services
- Repositories
- Widgets
- Utilities
- Themes
- Navigation
- Animations
- README documentation

The app should feel like a premium fintech product similar to:
- Wallet
- Money Manager
- Mint
- YNAB
- Revolut
- Monzo

Focus heavily on:
- User experience
- Performance
- Security
- Clean code
- Scalability
- Beautiful UI/UX