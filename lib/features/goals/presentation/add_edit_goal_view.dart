import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:coinpath/core/utils/app_icons.dart';
import 'package:coinpath/core/utils/date_text.dart';
import 'package:coinpath/features/goals/domain/goal.dart';
import 'package:coinpath/app/state/app_providers.dart';
import 'package:coinpath/core/utils/insets.dart';
import 'package:coinpath/app/widgets/money_field.dart';
import 'package:coinpath/core/widgets/field_label.dart';
import 'package:coinpath/core/widgets/color_swatch_picker.dart';
import 'package:coinpath/core/widgets/app_notice.dart';
import 'package:coinpath/core/widgets/confirm_dialog.dart';
import 'package:coinpath/core/widgets/primary_button.dart';
import 'package:coinpath/l10n/locale_config.dart';

class AddEditGoalView extends ConsumerStatefulWidget {
  final SavingsGoal? goalToEdit;

  const AddEditGoalView({super.key, this.goalToEdit});

  @override
  ConsumerState<AddEditGoalView> createState() => _AddEditGoalViewState();
}

class _AddEditGoalViewState extends ConsumerState<AddEditGoalView> {
  late TextEditingController _nameController;
  late MoneyEditingController _targetController;
  late MoneyEditingController _initialController;
  late TextEditingController _notesController;
  late DateTime _targetDate;
  int _colorValue = 0xFF00897B;

  @override
  void initState() {
    super.initState();
    final g = widget.goalToEdit;
    _nameController = TextEditingController(text: g?.name ?? '');
    final decimals = ref.read(moneyProvider).decimals;
    _targetController = MoneyEditingController(
      amount: g?.targetAmount,
      decimals: decimals,
    );
    _initialController = MoneyEditingController(
      amount: g?.currentAmount,
      decimals: decimals,
    );
    _notesController = TextEditingController(text: g?.notes ?? '');
    _targetDate = g?.targetDate ?? DateTime.now().add(const Duration(days: 90));
    _colorValue = g?.colorValue ?? 0xFF00897B;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _initialController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final target = _targetController.amount ?? 0.0;
    final current = _initialController.amount ?? 0.0;

    if (name.isEmpty) {
      showNotice(
        ScaffoldMessenger.of(context),
        l10n.goalsErrName,
        kind: NoticeKind.error,
      );
      return;
    }
    if (target <= 0) {
      showNotice(
        ScaffoldMessenger.of(context),
        l10n.goalsErrTarget,
        kind: NoticeKind.error,
      );
      return;
    }

    final commands = ref.commands;
    final isEditing = widget.goalToEdit != null;

    final goal = SavingsGoal(
      id: isEditing ? widget.goalToEdit!.id : '',
      name: name,
      targetAmount: target,
      currentAmount: current,
      targetDate: _targetDate,
      colorValue: _colorValue,
      iconCode: widget.goalToEdit?.iconCode ?? AppIcons.codeOf(Icons.savings),
      notes: _notesController.text.trim(),
      contributions: isEditing ? widget.goalToEdit!.contributions : [],
    );

    if (isEditing) {
      await commands.updateGoal(goal);
    } else {
      await commands.addGoal(goal);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = context.activeLanguageTag;
    final theme = Theme.of(context);
    final isEditing = widget.goalToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.goalsEditTitle : l10n.goalsNewTitle),
        actions: [
          if (isEditing)
            IconButton(
              tooltip: l10n.goalsDeleteTooltip,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final goal = widget.goalToEdit!;
                final confirm = await confirmDestructive(
                  context,
                  title: l10n.goalsDeleteTitle,
                  message: l10n.goalsDeleteMessage(goal.name),
                  confirmLabel: l10n.actionDelete,
                );
                if (!confirm || !context.mounted) return;
                final commands = ref.commands;
                final messenger = ScaffoldMessenger.of(context);
                final goals = ref.read(goalsProvider);
                final index = goals.indexWhere((g) => g.id == goal.id);
                await commands.deleteGoal(goal.id);
                if (context.mounted) Navigator.pop(context);
                showUndoSnackBar(
                  messenger,
                  l10n.goalsDeleted(goal.name),
                  () => commands.addGoal(goal, index: index < 0 ? null : index),
                  actionLabel: l10n.actionUndo,
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: context.scrollPadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FieldLabel(l10n.goalsNameLabel),
            const SizedBox(height: 8),
            Semantics(
              label: l10n.goalsNameLabel,
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: l10n.goalsNameHint,
                  prefixIcon: const Icon(Icons.flag_outlined),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(l10n.goalsTargetAmount),
                      const SizedBox(height: 8),
                      MoneyField(
                        controller: _targetController,
                        label: l10n.goalsTargetAmount,
                        showLabel: false,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FieldLabel(
                        isEditing
                            ? l10n.goalsCurrentSaved
                            : l10n.goalsStartingAmount,
                      ),
                      const SizedBox(height: 8),
                      MoneyField(
                        controller: _initialController,
                        label: isEditing
                            ? l10n.goalsCurrentSaved
                            : l10n.goalsStartingAmount,
                        showLabel: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FieldLabel(l10n.goalsTargetDate),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              label: l10n.goalsTargetDateA11y(
                DateText.longDate(_targetDate, locale: tag),
              ),
              excludeSemantics: true,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final initial = DateTime(
                    _targetDate.year,
                    _targetDate.month,
                    _targetDate.day,
                  );
                  final first = initial.isBefore(today) ? initial : today;
                  final lastBound = DateTime(2040);
                  final last = initial.isAfter(lastBound) ? initial : lastBound;
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: initial,
                    firstDate: first,
                    lastDate: last,
                  );
                  if (picked != null && mounted) {
                    setState(() => _targetDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          DateText.longDate(_targetDate, locale: tag),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            FieldLabel(l10n.accountsColorAccent),
            const SizedBox(height: 8),
            ColorSwatchPicker(
              selected: _colorValue,
              onChanged: (value) => setState(() => _colorValue = value),
            ),
            const SizedBox(height: 20),
            FieldLabel(l10n.txFormNotes),
            const SizedBox(height: 8),
            Semantics(
              label: l10n.txFormNotes,
              child: TextField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(hintText: l10n.goalsNotesHint),
              ),
            ),
            const SizedBox(height: 32),
            PrimaryButton(
              height: 56,
              onPressed: _save,
              child: Text(
                isEditing ? l10n.actionSaveChanges : l10n.goalsCreate,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
