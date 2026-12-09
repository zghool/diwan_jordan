import '../models/guest_region_selection.dart';

abstract interface class GuestRegionPreferencesRepository {
  Future<GuestRegionSelection?> getSelection();

  Future<void> saveSelection(GuestRegionSelection selection);

  Future<void> clearSelection();
}
