import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/data/dua_library_content.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/dua/providers/saved_duas_providers.dart';

class DuaLibraryScreen extends ConsumerStatefulWidget {
  const DuaLibraryScreen({super.key});

  @override
  ConsumerState<DuaLibraryScreen> createState() => _DuaLibraryScreenState();
}

class _DuaLibraryScreenState extends ConsumerState<DuaLibraryScreen> {
  String _category = 'All';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final saved = ref.watch(savedDuasProvider);
    final filtered = DuaLibraryContent.filter(
      category: _category,
      query: _search.text,
    );

    return SubPageScaffold(
      title: 'Dua library',
      subtitle:
          '${DuaLibraryContent.duas.length} duas · tap to copy · bookmark to save.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => context.push(RoutePaths.featureSavedDuas),
              icon: const Icon(Icons.bookmark),
              label: const Text('Saved duas'),
            ),
          ),
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search duas…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                    ),
              filled: true,
              fillColor: sl.cardBackground,
              border: OutlineInputBorder(
                borderRadius: AppRadius.largeRadius,
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DuaLibraryContent.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, i) {
                final cat = DuaLibraryContent.categories[i];
                final selected = _category == cat;
                return FilterChip(
                  label: Text(cat, style: const TextStyle(fontSize: 12)),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${filtered.length} shown',
            style: AppTextStyles.caption(
              isDark: sl.isDark,
              color: sl.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
              child: Text(
                'No duas match your search.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
              ),
            )
          else
            ...filtered.map((d) {
              final isSaved = saved.maybeWhen(
                data: (list) =>
                    ref.read(savedDuasProvider.notifier).isTitleSaved(d.title, list),
                orElse: () => false,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: _DuaCard(
                  entry: d,
                  isSaved: isSaved,
                  onCopy: () {
                    final refLine =
                        d.reference != null ? '\n(${d.reference})' : '';
                    Clipboard.setData(
                      ClipboardData(
                        text:
                            '${d.arabic}\n${d.transliteration}\n${d.translation}$refLine',
                      ),
                    );
                    AppSnackBar.show(
                      context,
                      message: 'Dua copied',
                      type: AppSnackBarType.success,
                    );
                  },
                  onBookmark: () async {
                    if (isSaved) {
                      AppSnackBar.show(
                        context,
                        message: 'Already saved — see Saved duas',
                        type: AppSnackBarType.info,
                      );
                      return;
                    }
                    await ref.read(savedDuasProvider.notifier).saveDua(
                          title: d.title,
                          arabic: d.arabic,
                          transliteration: d.transliteration,
                          translation: d.translation,
                        );
                    if (context.mounted) {
                      AppSnackBar.show(
                        context,
                        message: 'Saved to your account',
                        type: AppSnackBarType.success,
                      );
                    }
                  },
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({
    required this.entry,
    required this.isSaved,
    required this.onCopy,
    required this.onBookmark,
  });

  final DuaEntry entry;
  final bool isSaved;
  final VoidCallback onCopy;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Material(
      color: sl.cardBackground,
      borderRadius: AppRadius.largeRadius,
      child: InkWell(
        onTap: onCopy,
        borderRadius: AppRadius.largeRadius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          style: AppTextStyles.title(isDark: sl.isDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          entry.category,
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? context.iconAccent : null,
                    ),
                    onPressed: onBookmark,
                  ),
                ],
              ),
              Text(
                entry.arabic,
                style: AppTextStyles.title(isDark: sl.isDark).copyWith(fontSize: 22),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                entry.transliteration,
                style: AppTextStyles.caption(isDark: sl.isDark),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                entry.translation,
                style: AppTextStyles.body(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
              ),
              if (entry.reference != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  entry.reference!,
                  style: AppTextStyles.caption(
                    isDark: sl.isDark,
                    color: sl.textSecondary,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
