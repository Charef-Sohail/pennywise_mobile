import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/savings_goal.dart';
import '../providers/savings_providers.dart';
import '../../../dashboard/utils/dashboard_utils.dart';

// ─── Savings Goals Page ────────────────────────────────────────────────────────

class SavingsPage extends ConsumerWidget {
  const SavingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final goals = ref.watch(savingsGoalsProvider);
    final summary = ref.watch(savingsSummaryProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ───────────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Savings Goals',
                              style: theme.textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          Text(
                            'Track your financial milestones',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.add_circle_rounded,
                          color: theme.colorScheme.primary, size: 32),
                      onPressed: () => _showAddEditSheet(context, ref),
                    ),
                  ],
                ),
              ),
            ),

            // ── Overall summary ──────────────────────────────────────────────
            if (goals.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: _SavingsSummaryCard(summary: summary),
                ),
              ),

            // ── Goal cards ───────────────────────────────────────────────────
            if (goals.isEmpty)
              SliverFillRemaining(child: _EmptyGoalsState(ref: ref))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _GoalCard(
                        goal: goals[i],
                        onEdit: () =>
                            _showAddEditSheet(ctx, ref, existing: goals[i]),
                        onDelete: () => ref
                            .read(savingsGoalsProvider.notifier)
                            .delete(goals[i].id),
                        onContribute: () =>
                            _showContributeDialog(ctx, ref, goals[i]),
                      ),
                    ),
                    childCount: goals.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAddEditSheet(BuildContext context, WidgetRef ref,
      {SavingsGoal? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEditGoalSheet(existing: existing, ref: ref),
    );
  }

  void _showContributeDialog(
      BuildContext context, WidgetRef ref, SavingsGoal goal) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add to ${goal.name}'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: '\$  ',
            hintText: '0.00',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final amount =
                  double.tryParse(ctrl.text.replaceAll(',', '.'));
              if (amount != null && amount > 0) {
                ref
                    .read(savingsGoalsProvider.notifier)
                    .contribute(goal.id, amount);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

// ── Summary card ──────────────────────────────────────────────────────────────

class _SavingsSummaryCard extends StatelessWidget {
  final ({double totalTarget, double totalSaved, int completed}) summary;
  const _SavingsSummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = summary.totalTarget > 0
        ? (summary.totalSaved / summary.totalTarget).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF06D6A0), Color(0xFF0AB68B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF06D6A0).withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Saved',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontWeight: FontWeight.w500)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${summary.completed} completed',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            formatCurrency(summary.totalSaved),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5),
          ),
          Text(
            'of ${formatCurrency(summary.totalTarget)} target',
            style:
                TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(progress * 100).toStringAsFixed(0)}% of total goal achieved',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ── Goal card ─────────────────────────────────────────────────────────────────

class _GoalCard extends StatelessWidget {
  final SavingsGoal goal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onContribute;

  const _GoalCard({
    required this.goal,
    required this.onEdit,
    required this.onDelete,
    required this.onContribute,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = goal.progress;
    final daysLeft = goal.daysLeft;

    return Dismissible(
      key: Key(goal.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(Icons.delete_rounded, color: theme.colorScheme.error),
      ),
      onDismissed: (_) => onDelete(),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Coloured header strip
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    goal.color,
                    goal.color.withValues(alpha: 0.65),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(goal.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(goal.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                        if (goal.note != null)
                          Text(goal.note!,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 12)),
                      ],
                    ),
                  ),
                  // Action buttons
                  IconButton(
                    icon: const Icon(Icons.edit_rounded,
                        color: Colors.white, size: 20),
                    onPressed: onEdit,
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(4),
                  ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  // Amount row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Saved',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              )),
                          Text(
                            formatCurrency(goal.savedAmount),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: goal.color,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('Target',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              )),
                          Text(
                            formatCurrency(goal.targetAmount),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor:
                          goal.color.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation<Color>(goal.color),
                      minHeight: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        goal.isCompleted
                            ? '🎉 Goal completed!'
                            : '${(progress * 100).toStringAsFixed(0)}% achieved',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: goal.isCompleted
                              ? goal.color
                              : theme.colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                          fontWeight: goal.isCompleted
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                      Text(
                        daysLeft > 0
                            ? '$daysLeft days left'
                            : daysLeft == 0
                                ? 'Due today'
                                : 'Overdue',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: daysLeft < 0
                              ? const Color(0xFFFF6B6B)
                              : daysLeft < 14
                                  ? const Color(0xFFFFBE0B)
                                  : theme.colorScheme.onSurface
                                      .withValues(alpha: 0.45),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (!goal.isCompleted) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onContribute,
                        icon: const Icon(Icons.add_rounded, size: 16),
                        label: Text(
                            'Add ${formatCurrency(goal.remaining)} needed'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: goal.color,
                          side: BorderSide(
                              color: goal.color.withValues(alpha: 0.5)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding:
                              const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Add/Edit Goal Bottom Sheet ────────────────────────────────────────────────

class _AddEditGoalSheet extends StatefulWidget {
  final SavingsGoal? existing;
  final WidgetRef ref;

  const _AddEditGoalSheet({this.existing, required this.ref});

  @override
  State<_AddEditGoalSheet> createState() => _AddEditGoalSheetState();
}

class _AddEditGoalSheetState extends State<_AddEditGoalSheet> {
  final _nameCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _savedCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  late DateTime _targetDate;
  late GoalTemplate _template;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _targetDate = widget.existing?.targetDate ??
        DateTime.now().add(const Duration(days: 90));
    _template = kGoalTemplates.first;

    if (widget.existing != null) {
      final g = widget.existing!;
      _nameCtrl.text = g.name;
      _targetCtrl.text = g.targetAmount.toStringAsFixed(2);
      _savedCtrl.text = g.savedAmount.toStringAsFixed(2);
      _noteCtrl.text = g.note ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _targetCtrl.dispose();
    _savedCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  void _save() {
    final target =
        double.tryParse(_targetCtrl.text.replaceAll(',', '.'));
    if (_nameCtrl.text.trim().isEmpty || target == null || target <= 0) {
      return;
    }
    final saved =
        double.tryParse(_savedCtrl.text.replaceAll(',', '.')) ?? 0.0;

    final goal = SavingsGoal(
      id: widget.existing?.id,
      name: _nameCtrl.text.trim(),
      targetAmount: target,
      savedAmount: saved.clamp(0, target),
      targetDate: _targetDate,
      color: widget.existing?.color ?? _template.color,
      icon: widget.existing?.icon ?? _template.icon,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );

    if (_isEditing) {
      widget.ref.read(savingsGoalsProvider.notifier).update(goal);
    } else {
      widget.ref.read(savingsGoalsProvider.notifier).add(goal);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_isEditing ? 'Edit Goal' : 'New Goal',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),

                    // Template picker (only for new goals)
                    if (!_isEditing) ...[
                      Text('Category',
                          style: theme.textTheme.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 52,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: kGoalTemplates.map((t) {
                            final sel = t == _template;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _template = t;
                                if (_nameCtrl.text.isEmpty) {
                                  _nameCtrl.text = t.name;
                                }
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? t.color.withValues(alpha: 0.15)
                                      : theme.colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: sel
                                        ? t.color
                                        : Colors.transparent,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(t.icon,
                                        size: 16,
                                        color: sel
                                            ? t.color
                                            : theme.colorScheme.onSurface
                                                .withValues(alpha: 0.4)),
                                    const SizedBox(width: 6),
                                    Text(t.name,
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                          color: sel
                                              ? t.color
                                              : theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.6),
                                          fontWeight: sel
                                              ? FontWeight.bold
                                              : FontWeight.normal,
                                        )),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Name
                    _Label('Goal Name'),
                    const SizedBox(height: 8),
                    _Field(controller: _nameCtrl, hint: 'e.g. Vacation Fund'),
                    const SizedBox(height: 16),

                    // Amounts row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Label('Target Amount'),
                              const SizedBox(height: 8),
                              _Field(
                                  controller: _targetCtrl,
                                  hint: '0.00',
                                  prefix: '\$'),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Label('Already Saved'),
                              const SizedBox(height: 8),
                              _Field(
                                  controller: _savedCtrl,
                                  hint: '0.00',
                                  prefix: '\$'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Target date
                    _Label('Target Date'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color:
                                  theme.dividerColor.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded,
                                size: 18,
                                color: theme.colorScheme.primary),
                            const SizedBox(width: 10),
                            Text(
                              '${_targetDate.day}/${_targetDate.month}/${_targetDate.year}',
                              style: theme.textTheme.bodyMedium,
                            ),
                            const Spacer(),
                            Icon(Icons.chevron_right_rounded,
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.4)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Note
                    _Label('Note (optional)'),
                    const SizedBox(height: 8),
                    _Field(controller: _noteCtrl, hint: 'e.g. For Tokyo trip'),
                    const SizedBox(height: 24),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _save,
                        icon: Icon(_isEditing
                            ? Icons.check_rounded
                            : Icons.flag_rounded),
                        label:
                            Text(_isEditing ? 'Save Changes' : 'Create Goal'),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(fontWeight: FontWeight.w600));
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? prefix;

  const _Field({required this.controller, required this.hint, this.prefix});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      keyboardType: prefix != null
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: hint,
        prefixText: prefix != null ? '$prefix  ' : null,
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              BorderSide(color: theme.colorScheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 14),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyGoalsState extends StatelessWidget {
  final WidgetRef ref;
  const _EmptyGoalsState({required this.ref});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded,
              size: 72,
              color: theme.colorScheme.primary.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text('No savings goals yet',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 8),
          Text('Tap + to set your first goal',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
              )),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _AddEditGoalSheet(ref: ref),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create Goal'),
          ),
        ],
      ),
    );
  }
}
