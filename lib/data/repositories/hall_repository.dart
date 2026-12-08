import '../models/hall.dart';

abstract interface class HallRepository {
  Future<List<Hall>> getHalls({String? governorateId, String? subRegionId});

  Future<void> createHall(Hall hall);
}
