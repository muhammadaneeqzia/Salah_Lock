import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/dua/providers/saved_duas_providers.dart';

class SavedDuasScreen extends ConsumerWidget {
  const SavedDuasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sl = context.slTheme;
    final saved = ref.watch(savedDuasProvider);

    return SubPageScaffold(
      title: 'Saved duas',
      subtitle: 'Your favorites — synced with Supabase.',
      child: saved.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text('Error: $e'),
        data: (list) {
          if (list.isEmpty) {
            return Text(
              'No saved duas yet. Open Dua library and tap the bookmark icon.',
              style: AppTextStyles.body(isDark: sl.isDark, color: sl.textSecondary),
            );
          }
          return Column(
            children: list.map((d) {
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ListTile(
                  title: Text(d.title, style: AppTextStyles.bodyMedium(isDark: sl.isDark)),
                  subtitle: Text(
                    d.translation,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'copy') {
                        await Clipboard.setData(
                          ClipboardData(
                            text: '${d.arabic}\n${d.transliteration}\n${d.translation}',
                          ),
                        );
                        if (context.mounted) {
                          AppSnackBar.show(context, message: 'Copied', type: AppSnackBarType.success);
                        }
                      } else if (v == 'delete') {
                        await ref.read(savedDuasProvider.notifier).remove(d.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'copy', child: Text('Copy')),
                      PopupMenuItem(value: 'delete', child: Text('Remove')),
                    ],
                  ),
                  onTap: () async {
                    await Clipboard.setData(
                      ClipboardData(
                        text: '${d.arabic}\n${d.transliteration}\n${d.translation}',
                      ),
                    );
                    if (context.mounted) {
                      AppSnackBar.show(context, message: 'Copied', type: AppSnackBarType.success);
                    }
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
