import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/widgets/feedback/app_snackbar.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/db/lock/providers/lock_providers.dart';
class ManageLockedAppsScreen extends ConsumerStatefulWidget {
  const ManageLockedAppsScreen({super.key});

  @override
  ConsumerState<ManageLockedAppsScreen> createState() =>
      _ManageLockedAppsScreenState();
}

class _ManageLockedAppsScreenState extends ConsumerState<ManageLockedAppsScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.invalidate(installedAppsProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;
    final lock = ref.watch(appLockProvider);
    final appsAsync = ref.watch(installedAppsProvider);

    return SubPageScaffold(
      title: 'Choose apps to lock',
      subtitle:
          'Apps lock only when adhan time starts — verify salah to unlock.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search apps on your phone',
            ),
            onChanged: (v) => setState(() => _query = v.toLowerCase()),
          ),
          const SizedBox(height: AppSpacing.md),
          if (lock.blockedApps.isNotEmpty) ...[
            Text('Your locked apps', style: AppTextStyles.title(isDark: sl.isDark)),
            const SizedBox(height: AppSpacing.sm),
            ...lock.blockedApps.map(
              (app) => ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(app.appName),
                subtitle: Text(
                  app.packageName.isEmpty ? 'Invalid — remove & re-add' : app.packageName,
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      ref.read(appLockProvider.notifier).removeApp(app.id),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text('Installed on this device', style: AppTextStyles.title(isDark: sl.isDark)),
          const SizedBox(height: AppSpacing.sm),
          appsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Column(
              children: [
                Text('$e', style: AppTextStyles.caption(isDark: sl.isDark)),
                TextButton(
                  onPressed: () => ref.invalidate(installedAppsProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
            data: (apps) {
              final filtered = apps
                  .where(
                    (a) =>
                        a.name.toLowerCase().contains(_query) ||
                        a.packageName.toLowerCase().contains(_query),
                  )
                  .toList();

              if (filtered.isEmpty) {
                return Text(
                  'No apps found',
                  style: AppTextStyles.caption(isDark: sl.isDark),
                );
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final app = filtered[index];
                  final already = lock.blockedApps.any(
                    (b) => b.packageName == app.packageName,
                  );
                  return ListTile(
                    title: Text(app.name),
                    subtitle: Text(
                      app.packageName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: already
                        ? const Icon(Icons.check, color: Colors.teal)
                        : TextButton(
                            child: const Text('Add'),
                            onPressed: () async {
                              await ref.read(appLockProvider.notifier).addApp(
                                    app.name,
                                    app.packageName,
                                  );
                              if (context.mounted) {
                                AppSnackBar.show(
                                  context,
                                  message:
                                      '${app.name} locks at prayer time only',
                                  type: AppSnackBarType.success,
                                );
                              }
                            },
                          ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
