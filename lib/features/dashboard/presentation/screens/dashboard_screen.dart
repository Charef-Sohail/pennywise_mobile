import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/chart_widgets.dart';
import '../../../../features/transactions/presentation/screens/transactions_page.dart';
import '../../../../features/transactions/presentation/screens/add_edit_transaction_screen.dart';
import '../../../../features/analytics/presentation/screens/analytics_page.dart';
import '../../../../features/budgets/presentation/screens/budgets_page.dart';
import '../../../../features/savings/presentation/screens/savings_page.dart';
import '../../../../features/profile/presentation/screens/profile_page.dart';
import '../../../../features/settings/presentation/screens/settings_page.dart';
import '../../../../features/settings/presentation/providers/settings_providers.dart';

/// Main dashboard screen — responsive layout adapts to mobile / tablet / desktop
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isTablet = width >= 600;
    final isDesktop = width >= 1100;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: isDesktop
          ? _DesktopLayout(
              navIndex: _navIndex,
              onNavChange: (i) => setState(() => _navIndex = i))
          : isTablet
              ? _TabletLayout(
                  navIndex: _navIndex,
                  onNavChange: (i) => setState(() => _navIndex = i))
              : _MobileLayout(
                  navIndex: _navIndex,
                  onNavChange: (i) => setState(() => _navIndex = i)),
    );
  }
}

// ── Page list (shared across layouts) ──────────────────────────────────────────

List<Widget> _buildPages(
  BuildContext context, {
  VoidCallback? onGoToTransactions,
}) =>
    [
      _DashboardBody(onGoToTransactions: onGoToTransactions),
      const TransactionsPage(),
      const AnalyticsPage(),
      const BudgetsPage(),
      const SavingsPage(),
    ];

// ─── Mobile layout ─────────────────────────────────────────────────────────────

class _MobileLayout extends ConsumerWidget {
  final int navIndex;
  final ValueChanged<int> onNavChange;

  const _MobileLayout({required this.navIndex, required this.onNavChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: IndexedStack(
        index: navIndex,
        children: _buildPages(context,
            onGoToTransactions: () => onNavChange(1)),
      ),
      floatingActionButton: navIndex == 0
          ? _AddTransactionFAB()
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _BottomNav(
        currentIndex: navIndex,
        onTap: onNavChange,
      ),
    );
  }
}

// ─── Tablet layout ─────────────────────────────────────────────────────────────

class _TabletLayout extends ConsumerWidget {
  final int navIndex;
  final ValueChanged<int> onNavChange;

  const _TabletLayout({required this.navIndex, required this.onNavChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: navIndex,
            onDestinationSelected: onNavChange,
            labelType: NavigationRailLabelType.all,
            destinations: _navDestinations
                .map((d) => NavigationRailDestination(
                      icon: Icon(d.icon),
                      label: Text(d.label),
                    ))
                .toList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: navIndex,
              children: _buildPages(context,
                  onGoToTransactions: () => onNavChange(1)),
            ),
          ),
        ],
      ),
      floatingActionButton: navIndex == 0 ? _AddTransactionFAB() : null,
    );
  }
}

// ─── Desktop layout ─────────────────────────────────────────────────────────────

class _DesktopLayout extends ConsumerWidget {
  final int navIndex;
  final ValueChanged<int> onNavChange;

  const _DesktopLayout({required this.navIndex, required this.onNavChange});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 240,
            color: theme.colorScheme.surface,
            child: Column(
              children: [
                const SizedBox(height: 48),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      const Icon(Icons.account_balance_wallet_rounded,
                          size: 28, color: Color(0xFF6200EE)),
                      const SizedBox(width: 10),
                      Text(
                        'PennyWise',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF6200EE),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                ..._navDestinations.asMap().entries.map((entry) {
                  final i = entry.key;
                  final dest = entry.value;
                  final sel = i == navIndex;
                  return InkWell(
                    onTap: () => onNavChange(i),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: sel
                            ? theme.colorScheme.primary.withValues(alpha: 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            dest.icon,
                            color: sel
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            dest.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight:
                                  sel ? FontWeight.bold : FontWeight.normal,
                              color: sel
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const Spacer(),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor:
                            theme.colorScheme.primary.withValues(alpha: 0.15),
                        child: Icon(Icons.person, color: theme.colorScheme.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'John Doe',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.logout_rounded,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.5)),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Stack(
              children: [
                IndexedStack(
                  index: navIndex,
                  children: _buildPages(context,
                      onGoToTransactions: () => onNavChange(1)),
                ),
                if (navIndex == 0)
                  Positioned(
                    right: 24,
                    bottom: 24,
                    child: _AddTransactionFAB(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Dashboard home body ───────────────────────────────────────────────────────

class _DashboardBody extends ConsumerWidget {
  final VoidCallback? onGoToTransactions;
  const _DashboardBody({this.onGoToTransactions});

  void _openAdd(BuildContext context, {TransactionType? defaultType}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddEditTransactionScreen(
          existing: defaultType == null
              ? null
              : TransactionModel(
                  title: '',
                  amount: 0,
                  type: defaultType,
                  category: defaultType == TransactionType.income
                      ? TransactionCategory.salary
                      : TransactionCategory.food,
                  date: DateTime.now(),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final recent = ref.watch(recentTransactionsProvider);
    final weeklyData = ref.watch(weeklyBalancesProvider);
    final categoryData = ref.watch(categoryTotalsProvider);
    final settings = ref.watch(settingsProvider);
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 600;

    // Build initials from user name
    final initials = settings.userName
        .trim()
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    void openProfile() => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProfilePage()),
        );

    void openSettings() => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SettingsPage()),
        );

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── App Bar ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          settings.userName,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: openSettings,
                    icon: Icon(
                      Icons.settings_rounded,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: openProfile,
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor:
                          settings.accentColor.withValues(alpha: 0.15),
                      child: Text(
                        initials,
                        style: TextStyle(
                          color: settings.accentColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Balance Card ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: BalanceCard(
                totalBalance: summary.totalBalance,
                monthlyIncome: summary.monthlyIncome,
                monthlyExpenses: summary.monthlyExpenses,
                monthlySavings: summary.monthlySavings,
              ),
            ),
          ),

          // ── Quick Actions ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: QuickActionsGrid(
                onAddIncome: () => _openAdd(context,
                    defaultType: TransactionType.income),
                onAddExpense: () => _openAdd(context,
                    defaultType: TransactionType.expense),
              ),
            ),
          ),

          // ── Charts ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: WeeklyBarChart(weeklyData: weeklyData)),
                        const SizedBox(width: 20),
                        Expanded(
                          child: categoryData.isNotEmpty
                              ? SpendingPieChart(categoryTotals: categoryData)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        WeeklyBarChart(weeklyData: weeklyData),
                        const SizedBox(height: 24),
                        if (categoryData.isNotEmpty)
                          SpendingPieChart(categoryTotals: categoryData),
                      ],
                    ),
            ),
          ),

          // ── Recent Transactions header ─────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: SectionHeader(
                title: 'Recent Transactions',
                onSeeAll: onGoToTransactions,
              ),
            ),
          ),

          // ── Recent list ────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final tx = recent[index];
                  return TransactionListTile(
                    key: Key(tx.id),
                    transaction: tx,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        fullscreenDialog: true,
                        builder: (_) =>
                            AddEditTransactionScreen(existing: tx),
                      ),
                    ),
                    onDelete: () {
                      ref.read(transactionsProvider.notifier).delete(tx.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${tx.title} deleted'),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () =>
                                ref.read(transactionsProvider.notifier).add(tx),
                          ),
                        ),
                      );
                    },
                  );
                },
                childCount: recent.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning 👋';
    if (h < 17) return 'Good afternoon 👋';
    return 'Good evening 👋';
  }
}

// ─── Placeholder pages ─────────────────────────────────────────────────────────

class _PlaceholderPage extends StatelessWidget {
  final IconData icon;
  final String label;
  const _PlaceholderPage({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 64,
              color: theme.colorScheme.primary.withValues(alpha: 0.35)),
          const SizedBox(height: 16),
          Text(
            label,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coming soon…',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── FAB ───────────────────────────────────────────────────────────────────────

class _AddTransactionFAB extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'add_tx_fab',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const AddEditTransactionScreen(),
        ),
      ),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add'),
      backgroundColor: const Color(0xFF6200EE),
      foregroundColor: Colors.white,
    );
  }
}

// ─── Bottom Navigation ─────────────────────────────────────────────────────────

class _NavDest {
  final IconData icon;
  final String label;
  const _NavDest(this.icon, this.label);
}

const _navDestinations = [
  _NavDest(Icons.home_rounded, 'Home'),
  _NavDest(Icons.receipt_long_rounded, 'Transactions'),
  _NavDest(Icons.pie_chart_rounded, 'Analytics'),
  _NavDest(Icons.account_balance_wallet_rounded, 'Budgets'),
  _NavDest(Icons.flag_rounded, 'Goals'),
];

class _BottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: _navDestinations.map((d) {
        return NavigationDestination(icon: Icon(d.icon), label: d.label);
      }).toList(),
    );
  }
}
