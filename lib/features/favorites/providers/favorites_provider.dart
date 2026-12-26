import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/car_model.dart';
import '../../../data/repositories/app_repository.dart';

/// Manages the set of favorited car IDs across the entire app,
/// seeded from [AppRepository] so demo presentations start with saved items.
class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    return ref.read(appRepositoryProvider).getInitialFavoriteCarIds();
  }

  void toggleFavorite(String carId) {
    final updated = Set<String>.from(state);
    if (updated.contains(carId)) {
      updated.remove(carId);
    } else {
      updated.add(carId);
    }
    state = Set<String>.unmodifiable(updated);
  }

  bool isFavorite(String carId) => state.contains(carId);
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, Set<String>>(
  FavoritesNotifier.new,
);

/// Derived provider returning full [CarModel] objects currently in favorites.
final favoriteCarsProvider = Provider<List<CarModel>>((ref) {
  final favoriteIds = ref.watch(favoritesProvider);
  final allCars = ref.watch(appRepositoryProvider).getCars();
  return allCars
      .where((car) => favoriteIds.contains(car.id))
      .toList(growable: false);
});
