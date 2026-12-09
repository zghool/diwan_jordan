// FAKE DATA — replace with Firebase implementation later. Keep method signatures identical.
import '../../models/guest_region_selection.dart';
import '../guest_region_preferences_repository.dart';

class FakeGuestRegionPreferencesRepository
    implements GuestRegionPreferencesRepository {
  GuestRegionSelection? _selection;

  @override
  Future<GuestRegionSelection?> getSelection() async => _selection;

  @override
  Future<void> saveSelection(GuestRegionSelection selection) async {
    _selection = selection;
  }

  @override
  Future<void> clearSelection() async {
    _selection = null;
  }
}
