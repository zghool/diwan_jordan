import 'package:flutter/services.dart';

import '../models/guest_region_selection.dart';
import 'guest_region_preferences_repository.dart';

class AndroidGuestRegionPreferencesRepository
    implements GuestRegionPreferencesRepository {
  const AndroidGuestRegionPreferencesRepository();

  static const MethodChannel _channel = MethodChannel(
    'jo.diwan/guest_region_preferences',
  );

  @override
  Future<GuestRegionSelection?> getSelection() async {
    final saved = await _channel.invokeMapMethod<String, String>(
      'getSelection',
    );
    final governorateId = saved?['governorateId'];
    final subRegionId = saved?['subRegionId'];
    if (governorateId == null || subRegionId == null) return null;
    return GuestRegionSelection(
      governorateId: governorateId,
      subRegionId: subRegionId,
    );
  }

  @override
  Future<void> saveSelection(GuestRegionSelection selection) =>
      _channel.invokeMethod<void>('saveSelection', {
        'governorateId': selection.governorateId,
        'subRegionId': selection.subRegionId,
      });

  @override
  Future<void> clearSelection() =>
      _channel.invokeMethod<void>('clearSelection');
}
