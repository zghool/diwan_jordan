import '../models/hall.dart';

abstract interface class HallRepository {
  Future<List<Hall>> getHalls({String? governorateId, String? subRegionId});

  Future<void> createHall(Hall hall);

  Future<void> updateHall(Hall hall);

  Future<void> deleteHall(String hallId);
}
