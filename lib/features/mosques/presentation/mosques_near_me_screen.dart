import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:nimazapp/core/constants/app_colors.dart';
import 'package:nimazapp/core/constants/app_radius.dart';
import 'package:nimazapp/core/constants/app_spacing.dart';
import 'package:nimazapp/core/constants/app_text_styles.dart';
import 'package:nimazapp/core/extensions/context_extensions.dart';
import 'package:nimazapp/core/navigation/route_paths.dart';
import 'package:nimazapp/core/widgets/navigation/sub_page_scaffold.dart';
import 'package:nimazapp/core/widgets/primitives/themed_icon.dart';
import 'package:nimazapp/features/mosques/data/mosque_model.dart';
import 'package:nimazapp/features/mosques/providers/mosques_provider.dart';
import 'package:nimazapp/features/mosques/services/mosque_location_service.dart';
import 'package:nimazapp/features/mosques/utils/map_launcher.dart';

class MosquesNearMeScreen extends ConsumerStatefulWidget {
  const MosquesNearMeScreen({super.key});

  @override
  ConsumerState<MosquesNearMeScreen> createState() => _MosquesNearMeScreenState();
}

class _MosquesNearMeScreenState extends ConsumerState<MosquesNearMeScreen> {
  final _mapController = MapController();
  int _radiusMeters = 15000;

  void _search() {
    ref.read(mosquesProvider.notifier).load(radiusMeters: _radiusMeters);
  }

  void _fitMapToResults(MosquesState state) {
    if (state.userLat == null || state.userLon == null) return;
    final user = LatLng(state.userLat!, state.userLon!);
    final points = <LatLng>[user];
    for (final m in state.mosques) {
      points.add(LatLng(m.latitude, m.longitude));
    }
    if (points.length == 1) {
      _mapController.move(user, 14);
      return;
    }
    final bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(56),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mosquesProvider);
    final sl = context.slTheme;

    ref.listen<MosquesState>(mosquesProvider, (prev, next) {
      if (!next.isLoading &&
          next.mosques.isNotEmpty &&
          next.userLat != null &&
          (prev?.mosques.length != next.mosques.length ||
              prev?.userLat != next.userLat)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _fitMapToResults(next));
      }
    });

    return SubPageScaffold(
      title: 'Mosques near me',
      subtitle: 'Masjids from OpenStreetMap around your area.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.locationLabel != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    _sourceIcon(state.locationSource),
                    size: 18,
                    color: context.iconAccent,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Searching near ${state.locationLabel}',
                      style: AppTextStyles.caption(isDark: sl.isDark),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push(RoutePaths.profileEdit),
                    child: const Text('City'),
                  ),
                ],
              ),
            ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: _Banner(
                message: state.error!,
                onRetry: _search,
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final km in const [5, 10, 15, 20])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text('$km km'),
                      selected: _radiusMeters == km * 1000,
                      onSelected: state.isLoading
                          ? null
                          : (_) {
                              setState(() => _radiusMeters = km * 1000);
                              _search();
                            },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: AppRadius.largeRadius,
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.36,
              child: state.userLat == null || state.userLon == null
                  ? _MapPlaceholder(loading: state.isLoading)
                  : _MosqueMap(
                      controller: _mapController,
                      userLat: state.userLat!,
                      userLon: state.userLon!,
                      mosques: state.mosques,
                      selectedId: state.selectedId,
                      onMosqueTap: (m) {
                        ref.read(mosquesProvider.notifier).selectMosque(m.id);
                        _mapController.move(
                          LatLng(m.latitude, m.longitude),
                          16,
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  state.isLoading
                      ? 'Searching…'
                      : '${state.mosques.length} masjids found',
                  style: AppTextStyles.title(isDark: sl.isDark),
                ),
              ),
              IconButton(
                onPressed: state.isLoading ? null : _search,
                icon: const ThemedIcon(Icons.refresh, size: 22),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (state.isLoading)
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (state.mosques.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'No masjids on the map here yet. Set your city in Profile, enable GPS outdoors, or try 20 km.',
                style: AppTextStyles.body(
                  isDark: sl.isDark,
                  color: sl.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            )
          else
            ...state.mosques.map(
              (m) => _MosqueListTile(
                mosque: m,
                selected: state.selectedId == m.id,
                onTap: () {
                  ref.read(mosquesProvider.notifier).selectMosque(m.id);
                  _mapController.move(LatLng(m.latitude, m.longitude), 16);
                },
                onDirections: () => openMapsDirections(
                  m.latitude,
                  m.longitude,
                  label: m.name,
                ),
              ),
            ),
        ],
      ),
    );
  }

  IconData _sourceIcon(MosqueLocationSource? source) {
    return switch (source) {
      MosqueLocationSource.gps => Icons.my_location,
      MosqueLocationSource.prayerTimes => Icons.schedule,
      MosqueLocationSource.profile => Icons.person_pin_circle_outlined,
      MosqueLocationSource.city => Icons.location_city,
      null => Icons.place_outlined,
    };
  }
}

class _MosqueMap extends StatelessWidget {
  const _MosqueMap({
    required this.controller,
    required this.userLat,
    required this.userLon,
    required this.mosques,
    required this.selectedId,
    required this.onMosqueTap,
  });

  final MapController controller;
  final double userLat;
  final double userLon;
  final List<NearbyMosque> mosques;
  final String? selectedId;
  final ValueChanged<NearbyMosque> onMosqueTap;

  @override
  Widget build(BuildContext context) {
    final userPoint = LatLng(userLat, userLon);

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: userPoint,
        initialZoom: 14,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.aneeq.salahlock',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: userPoint,
              width: 48,
              height: 48,
              child: const _UserMarker(),
            ),
            ...mosques.map((m) {
              final selected = m.id == selectedId;
              return Marker(
                point: LatLng(m.latitude, m.longitude),
                width: 44,
                height: 52,
                child: GestureDetector(
                  onTap: () => onMosqueTap(m),
                  child: _MosqueMarker(selected: selected),
                ),
              );
            }),
          ],
        ),
      ],
    );
  }
}

class _UserMarker extends StatelessWidget {
  const _UserMarker();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 8,
          ),
        ],
      ),
      child: const Icon(Icons.person_pin, color: Colors.white, size: 26),
    );
  }
}

class _MosqueMarker extends StatelessWidget {
  const _MosqueMarker({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: selected ? AppColors.success : AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: const Icon(Icons.mosque, color: Colors.white, size: 20),
        ),
        Icon(
          Icons.arrow_drop_down,
          color: selected ? AppColors.success : AppColors.primary,
          size: 20,
        ),
      ],
    );
  }
}

class _MosqueListTile extends StatelessWidget {
  const _MosqueListTile({
    required this.mosque,
    required this.selected,
    required this.onTap,
    required this.onDirections,
  });

  final NearbyMosque mosque;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final sl = context.slTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.1)
            : sl.cardBackground,
        borderRadius: AppRadius.mediumRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.mediumRadius,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: context.iconAccent.withValues(alpha: 0.12),
                    borderRadius: AppRadius.mediumRadius,
                  ),
                  child: const Icon(Icons.mosque_outlined, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mosque.name,
                        style: AppTextStyles.bodyMedium(isDark: sl.isDark),
                      ),
                      if (mosque.address != null)
                        Text(
                          mosque.address!,
                          style: AppTextStyles.caption(
                            isDark: sl.isDark,
                            color: sl.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      mosque.distanceLabel,
                      style: AppTextStyles.caption(isDark: sl.isDark).copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.iconAccent,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: onDirections,
                      icon: const Icon(Icons.directions, size: 16),
                      label: const Text('Go'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.accentSoft.withValues(alpha: 0.3),
      child: Center(
        child: loading
            ? const CircularProgressIndicator()
            : const ThemedIcon(Icons.map_outlined, size: 48),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: AppRadius.mediumRadius,
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.warning, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption(isDark: context.slTheme.isDark),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
