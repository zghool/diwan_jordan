import 'package:cloud_firestore/cloud_firestore.dart';

import '../../fake/fake_events.dart';
import '../../fake/fake_governorates.dart';
import '../../fake/fake_halls.dart';
import '../../fake/fake_sub_regions.dart';
import '../initial_data_repository.dart';

class FirebaseInitialDataRepository implements InitialDataRepository {
  FirebaseInitialDataRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<void> seedMissingData() async {
    final batch = _firestore.batch();
    var hasWrites = false;

    hasWrites =
        await _seedIfEmpty(
          'governorates',
          fakeGovernorates.map((model) => (model.id, model.toMap())),
          batch,
        ) ||
        hasWrites;
    hasWrites =
        await _seedIfEmpty(
          'subRegions',
          fakeSubRegions.map((model) => (model.id, model.toMap())),
          batch,
        ) ||
        hasWrites;
    hasWrites =
        await _seedIfEmpty(
          'halls',
          fakeHalls.map(
            (model) => (model.id, {...model.toMap(), 'subAdminId': null}),
          ),
          batch,
        ) ||
        hasWrites;
    hasWrites =
        await _seedIfEmpty(
          'events',
          fakeEvents.map(
            (event) => (
              event.id,
              {
                ...event.toMap(),
                'createdBy': 'legacy-import',
                'startAt': Timestamp.fromDate(event.startAt),
                'endAt': Timestamp.fromDate(event.endAt),
              },
            ),
          ),
          batch,
        ) ||
        hasWrites;

    if (hasWrites) await batch.commit();
  }

  Future<bool> _seedIfEmpty(
    String collectionName,
    Iterable<(String, Map<String, dynamic>)> documents,
    WriteBatch batch,
  ) async {
    final collection = _firestore.collection(collectionName);
    final current = await collection.limit(1).get();
    if (current.docs.isNotEmpty) return false;

    for (final (id, data) in documents) {
      batch.set(collection.doc(id), data);
    }
    return true;
  }
}
