import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/extensions/theme_extensions.dart';
import 'package:nimazapp/core/widgets/buttons/ghost_button.dart';
import 'package:nimazapp/core/widgets/buttons/primary_button.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/tasbeeh/models/tasbeeh_model.dart';
import 'package:nimazapp/db/tasbeeh/providers/tasbeeh_providers.dart';

/// Personal tasbeeh — count syncs in realtime via Supabase (per user).
class DhikrCounterScreen extends ConsumerStatefulWidget {
  const DhikrCounterScreen({super.key});

  @override
  ConsumerState<DhikrCounterScreen> createState() => _DhikrCounterScreenState();
}

class _DhikrCounterScreenState extends ConsumerState<DhikrCounterScreen> {
  Future<void> _onTap() async {
    HapticFeedback.lightImpact();
    try {
      await ref.read(tasbeehListProvider.notifier).incrementSelected();
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.show(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final tasbeehAsync = ref.watch(tasbeehListProvider);
    final notifier = ref.read(tasbeehListProvider.notifier);
    final active = ref.watch(activeTasbeehProvider);

    return SubPageScaffold(
      title: 'Tasbeeh',
      subtitle: 'Apni marzi ki zikr — har device par live sync.',
      child: tasbeehAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Could not load tasbeeh: $e'),
        data: (list) {
          if (list.isEmpty) {
            return _EmptyTasbeeh(onCreate: () => _showCreateDialog(context, ref));
          }

          final t = active ?? list.first;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TasbeehPicker(
                items: list,
                selectedId: t.id,
                onSelect: notifier.select,
                onAdd: () => _showCreateDialog(context, ref),
              ),
              const SizedBox(height: AppSpacing.md),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _onTap,
                  borderRadius: AppRadius.largeRadius,
                  child: Ink(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    decoration: BoxDecoration(
                      gradient: sl.primaryGradient,
                      borderRadius: AppRadius.largeRadius,
                      boxShadow: sl.cardShadow,
                    ),
                    child: Column(
                    children: [
                      Text(
                        t.title,
                        style: AppTextStyles.displayMedium(color: Colors.white)
                            .copyWith(fontSize: 28),
                      ),
                      if (t.arabicLabel.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          t.arabicLabel,
                          style: AppTextStyles.body(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        '${t.count}',
                        style: AppTextStyles.displayLarge(color: Colors.white)
                            .copyWith(fontSize: 72, fontWeight: FontWeight.w300),
                      ),
                      if (t.targetCount != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: t.progress ?? 0,
                              minHeight: 8,
                              backgroundColor: Colors.white24,
                              color: t.targetReached
                                  ? AppColors.secondaryLight
                                  : Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Target ${t.targetCount} · ${t.targetReached ? 'Complete' : 'remaining ${t.targetCount! - t.count}'}',
                          style: AppTextStyles.caption(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Tap to count · synced live',
                        style: AppTextStyles.caption(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Lifetime total: ${t.totalLifetime}',
                style: AppTextStyles.caption(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      label: 'Reset',
                      onPressed: t.count == 0
                          ? null
                          : () async {
                              HapticFeedback.mediumImpact();
                              await notifier.resetSelected();
                            },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: PrimaryButton(
                      label: '+1',
                      onPressed: _onTap,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton.icon(
                onPressed: () => _confirmDelete(context, ref),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Delete this tasbeeh'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showCreateDialog(BuildContext context, WidgetRef ref) async {
    final titleCtrl = TextEditingController();
    final arabicCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New tasbeeh'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name (e.g. Ya Allah)',
                ),
              ),
              TextField(
                controller: arabicCtrl,
                decoration: const InputDecoration(
                  labelText: 'Arabic (optional)',
                ),
              ),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target count (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (ok != true || titleCtrl.text.trim().isEmpty) return;

    final target = int.tryParse(targetCtrl.text.trim());

    try {
      await ref.read(tasbeehListProvider.notifier).create(
            title: titleCtrl.text,
            arabicLabel: arabicCtrl.text,
            targetCount: target,
          );
      if (context.mounted) {
        AppSnackBar.show(
          context,
          message: 'Tasbeeh created',
          type: AppSnackBarType.success,
        );
      }
    } catch (e) {
      if (context.mounted) {
        AppSnackBar.show(
          context,
          message: e.toString(),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete tasbeeh?'),
        content: const Text('This counter will be removed from your account.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await ref.read(tasbeehListProvider.notifier).deleteSelected();
    }
  }
}

class _TasbeehPicker extends StatelessWidget {
  const _TasbeehPicker({
    required this.items,
    required this.selectedId,
    required this.onSelect,
    required this.onAdd,
  });

  final List<TasbeehModel> items;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ...items.map(
            (t) => Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: ChoiceChip(
                label: Text(t.title),
                selected: t.id == selectedId,
                onSelected: (_) => onSelect(t.id),
              ),
            ),
          ),
          ActionChip(
            avatar: Icon(Icons.add, size: 18, color: context.iconAccent),
            label: const Text('Custom'),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

class _EmptyTasbeeh extends StatelessWidget {
  const _EmptyTasbeeh({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Create your first tasbeeh',
          style: AppTextStyles.title(isDark: context.slTheme.isDark),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Add tasbeeh', onPressed: onCreate),
      ],
    );
  }
}
