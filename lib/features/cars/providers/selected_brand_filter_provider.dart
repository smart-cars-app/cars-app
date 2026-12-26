import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds the currently selected brand ID when navigating from the Home brands
/// strip to the Cars / Search catalog.
class SelectedBrandFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void selectBrand(String? brandId) {
    state = brandId;
  }

  void clear() {
    state = null;
  }
}

final selectedBrandFilterProvider =
    NotifierProvider<SelectedBrandFilterNotifier, String?>(
  SelectedBrandFilterNotifier.new,
);
