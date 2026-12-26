import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../data/models/car_model.dart';
import '../../../favorites/providers/favorites_provider.dart';

/// Reusable automotive card displaying vehicle photo, badges, favorite toggle,
/// key specs, and Saudi Riyal price — adaptive for Dark and Light modes.
class CarCard extends ConsumerWidget {
  const CarCard({
    super.key,
    required this.car,
    this.width,
    this.onTap,
    this.onFavoriteToggle,
  });

  final CarModel car;
  final double? width;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;

  IconData _fuelIcon(String fuelType) {
    switch (fuelType) {
      case CarFuelTypes.electric:
        return Icons.electric_bolt_rounded;
      case CarFuelTypes.hybrid:
        return Icons.eco_rounded;
      case CarFuelTypes.diesel:
        return Icons.local_gas_station_rounded;
      default:
        return Icons.local_gas_station_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isFavorite = ref.watch(
      favoritesProvider.select((ids) => ids.contains(car.id)),
    );
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: width,
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors.border),
          boxShadow: [
            BoxShadow(
              color: colors.cardShadow,
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap ?? () => context.push(AppRoutes.carDetails(car.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 142,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: car.mainImage,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: colors.surfaceMuted,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.directions_car_filled_rounded,
                            size: 38,
                            color: colors.textMuted,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topRight,
                              end: Alignment.bottomLeft,
                              colors: [
                                AppColors.midnightBg,
                                AppColors.midnightSurface,
                              ],
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.directions_car_filled_rounded,
                                size: 36,
                                color: Colors.white70,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                car.brandName,
                                style: textTheme.labelMedium?.copyWith(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.32),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.16),
                              ],
                              stops: const [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 10,
                        start: 10,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _CardBadge(
                              label: car.condition,
                              backgroundColor: car.isNew
                                  ? colors.primary
                                  : AppColors.warmAmber,
                              textColor: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            _CardBadge(
                              label: '${car.modelYear}',
                              backgroundColor:
                                  AppColors.midnightBg.withValues(alpha: 0.85),
                              textColor: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      PositionedDirectional(
                        top: 8,
                        end: 8,
                        child: _FavoriteButton(
                          isFavorite: isFavorite,
                          onPressed: () {
                            if (onFavoriteToggle != null) {
                              onFavoriteToggle!();
                            } else {
                              ref
                                  .read(favoritesProvider.notifier)
                                  .toggleFavorite(car.id);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primarySoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              car.brandName,
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            _fuelIcon(car.fuelType),
                            size: 14,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              car.fuelType,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        car.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'السعر النقدي',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.textMuted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  formatSar(car.priceSar),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: colors.primarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              size: 18,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardBadge extends StatelessWidget {
  const _CardBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Material(
      color: isDark
          ? AppColors.midnightSurface.withValues(alpha: 0.9)
          : Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: AnimatedScale(
            scale: isFavorite ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey<bool>(isFavorite),
                size: 19,
                color: isFavorite
                    ? AppColors.error
                    : context.appColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
