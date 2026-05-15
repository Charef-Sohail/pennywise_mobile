import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/chart_widgets.dart';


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

    // Responsive breakpoints
    final isTablet  = width >= 600;
    final isDesktop = width >= 1100;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: isDesktop
          ? _DesktopLayout(navIndex: _navIndex, onNavChange: (i) => setState(() => _navIndex = i))
          : isTablet
              ? _TabletLayout(navIndex: _navIndex, onNavChange: (i) => setState(() => _navIndex = i))
              : _MobileLayout(navIndex: _navIndex, onNavChange: (i) => setState(() => _navIndex = i)),
    );
  }
}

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
        children: const [
          _DashboardBody(),
          _PlaceholderPage(icon: Icons.receipt_long_rounded, label: 'Transactions'),
          _PlaceholderPage(icon: Icons.pie_chart_rounded, label: 'Analytics'),
          _PlaceholderPage(icon: Icons.account_circle_rounded, label: 'Profile'),
        ],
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
              children: const [
                _DashboardBody(),
                _PlaceholderPage(icon: Icons.receipt_long_rounded, label: 'Transactions'),
                _PlaceholderPage(icon: Icons.pie_chart_rounded, label: 'Analytics'),
                _PlaceholderPage(icon: Icons.account_circle_rounded, label: 'Profile'),
              ],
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
                  final i    = entry.key;
                  final dest = entry.value;
                  final sel  = i == navIndex;
                  return InkWell(
                    onTap: () => onNavChange(i),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                                : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            dest.label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                              color: sel
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface.withValues(alpha: 0.7),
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
                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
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
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.5)),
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
            child: IndexedStack(
              index: navIndex,
              children: const [
                _DashboardBody(),
                _PlaceholderPage(icon: Icons.receipt_long_rounded, label: 'Transactions'),
                _PlaceholderPage(icon: Icons.pie_chart_rounded, label: 'Analytics'),
                _PlaceholderPage(icon: Icons.account_circle_rounded, label: 'Profile'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared dashboard body ─────────────────────────────────────────────────────

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary       = ref.watch(dashboardSummaryProvider);
    final recent        = ref.watch(recentTransactionsProvider);
    final weeklyData    = ref.watch(weeklyBalancesProvider);
    final categoryData  = ref.watch(categoryTotalsProvider);
    final theme         = Theme.of(context);
    final width         = MediaQuery.of(context).size.width;
    final isWide        = width >= 600;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // ── App Bar ──────────────────────────────────────────────────────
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
                          'Good morning 👋',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'John Doe',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Notification icon
                  IconButton(
                    onPressed: () {},
                    icon: Badge(
                      isLabelVisible: true,
                      smallSize: 8,
                      child: Icon(
                        Icons.notifications_rounded,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                    child: Icon(Icons.person, color: theme.colorScheme.primary),
                  ),
                ],
              ),
            ),
          ),

          // ── Balance Card ─────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: BalanceCard(
                totalBalance:    summary.totalBalance,
                monthlyIncome:   summary.monthlyIncome,
                monthlyExpenses: summary.monthlyExpenses,
                monthlySavings:  summary.monthlySavings,
              ),
            ),
          ),

          // ── Quick Actions ────────────────────────────────────────────────
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: QuickActionsGrid(),
            ),
          ),

          // ── Charts (side-by-side on wide screens) ────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: WeeklyBarChart(weeklyData: weeklyData),
                        ),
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

          // ── Recent Transactions ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: SectionHeader(
                title: 'Recent Transactions',
                onSeeAll: () {},
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final tx = recent[index];
                  return TransactionListTile(
                    transaction: tx,
                    onTap: () {},
                    onDelete: () {
                      // Stub — wire to repository later
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${tx.title} deleted'),
                          action: SnackBarAction(label: 'Undo', onPressed: () {}),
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
          Icon(icon, size: 64,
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
      onPressed: () {},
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
  _NavDest(Icons.home_rounded,              'Home'),
  _NavDest(Icons.receipt_long_rounded,      'Transactions'),
  _NavDest(Icons.pie_chart_rounded,         'Analytics'),
  _NavDest(Icons.account_circle_rounded,    'Profile'),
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
