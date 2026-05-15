import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/transaction_model.dart';
import '../providers/transactions_providers.dart';
import '../screens/add_edit_transaction_screen.dart';
import '../../../../features/dashboard/utils/dashboard_utils.dart';
import '../../../../features/dashboard/presentation/widgets/dashboard_widgets.dart';

// ─── Transactions Page (used in bottom nav index 1) ────────────────────────────

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = ref.watch(filteredTransactionsProvider);
    final filter = ref.watch(transactionFilterProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Transactions',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.add_circle_rounded,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                    onPressed: () => _openAddEdit(context),
                  ),
                ],
              ),
            ),

            // ── Search bar ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (q) =>
                    ref.read(transactionFilterProvider.notifier).setQuery(q),
                decoration: InputDecoration(
                  hintText: 'Search transactions…',
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: filter.query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            ref
                                .read(transactionFilterProvider.notifier)
                                .setQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                        color: theme.colorScheme.primary, width: 1.5),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                ),
              ),
            ),

            // ── Filter chips ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // All / Income / Expense type filter
                    _FilterChip(
                      label: 'All',
                      selected: filter.type == null,
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .setType(null),
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Income',
                      selected: filter.type == TransactionType.income,
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .setType(TransactionType.income),
                      color: const Color(0xFF06D6A0),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: 'Expense',
                      selected: filter.type == TransactionType.expense,
                      onTap: () => ref
                          .read(transactionFilterProvider.notifier)
                          .setType(TransactionType.expense),
                      color: const Color(0xFFFF6B6B),
                    ),
                    const SizedBox(width: 12),
                    // Vertical divider
                    Container(
                        height: 24,
                        width: 1,
                        color: theme.dividerColor.withValues(alpha: 0.5)),
                    const SizedBox(width: 12),
                    // Category quick filters
                    ...TransactionCategory.values.map((cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _FilterChip(
                            label: cat.label.split(' ').first,
                            selected: filter.category == cat,
                            onTap: () => ref
                                .read(transactionFilterProvider.notifier)
                                .setCategory(
                                    filter.category == cat ? null : cat),
                            color: cat.color,
                            icon: cat.icon,
                          ),
                        )),
                  ],
                ),
              ),
            ),

            // ── Summary strip ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _SummaryStrip(transactions: filtered),
            ),

            // ── Transaction list ─────────────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? _EmptyState(hasFilter: filter.query.isNotEmpty ||
                      filter.type != null ||
                      filter.category != null)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final tx = filtered[i];
                        return TransactionListTile(
                          key: Key(tx.id),
                          transaction: tx,
                          onTap: () => _openAddEdit(context, existing: tx),
                          onDelete: () {
                            ref
                                .read(transactionsProvider.notifier)
                                .delete(tx.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${tx.title} deleted'),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () => ref
                                      .read(transactionsProvider.notifier)
                                      .add(tx),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddEdit(BuildContext context, {TransactionModel? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AddEditTransactionScreen(existing: existing),
      ),
    );
  }
}

// ── Summary strip (income / expense totals for filtered list) ─────────────────

class _SummaryStrip extends StatelessWidget {
  final List<TransactionModel> transactions;

  const _SummaryStrip({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final income =
        transactions.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final expense =
        transactions.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Strip(
              label: 'In',
              amount: income,
              color: const Color(0xFF06D6A0),
              icon: Icons.arrow_downward_rounded,
            ),
          ),
          Container(
              width: 1,
              height: 32,
              color: theme.dividerColor.withValues(alpha: 0.4)),
          Expanded(
            child: _Strip(
              label: 'Out',
              amount: expense,
              color: const Color(0xFFFF6B6B),
              icon: Icons.arrow_upward_rounded,
            ),
          ),
          Container(
              width: 1,
              height: 32,
              color: theme.dividerColor.withValues(alpha: 0.4)),
          Expanded(
            child: _Strip(
              label: 'Net',
              amount: income - expense,
              color: (income - expense) >= 0
                  ? const Color(0xFF06D6A0)
                  : const Color(0xFFFF6B6B),
              icon: Icons.balance_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _Strip(
      {required this.label,
      required this.amount,
      required this.color,
      required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.55))),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          formatCurrency(amount.abs()),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 12,
              ),
        ),
      ],
    );
  }
}

// ── Filter chip ───────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  final IconData? icon;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : theme.dividerColor.withValues(alpha: 0.4),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14,
                  color: selected
                      ? color
                      : theme.colorScheme.onSurface.withValues(alpha: 0.5)),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: selected
                    ? color
                    : theme.colorScheme.onSurface.withValues(alpha: 0.65),
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool hasFilter;
  const _EmptyState({required this.hasFilter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasFilter
                ? Icons.search_off_rounded
                : Icons.receipt_long_rounded,
            size: 64,
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilter ? 'No matches found' : 'No transactions yet',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilter
                ? 'Try adjusting your filters'
                : 'Tap + to add your first transaction',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}
