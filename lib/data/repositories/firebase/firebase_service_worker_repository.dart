import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/service_worker.dart';
import '../service_worker_repository.dart';

class FirebaseServiceWorkerRepository implements ServiceWorkerRepository {
  FirebaseServiceWorkerRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Future<List<ServiceWorker>> getWorkers() async {
    final snapshot = await _firestore.collection('workers').get();
    return snapshot.docs
        .map(
          (document) => ServiceWorker.fromMap({
            ...document.data(),
            'id': document.id,
          }),
        )
        .toList(growable: false);
  }

  @override
  Future<void> addWorker(ServiceWorker worker) => _firestore
      .collection('workers')
      .doc(worker.id)
      .set(worker.toMap());

  @override
  Future<void> updateWorker(ServiceWorker worker) => _firestore
      .collection('workers')
      .doc(worker.id)
      .set(worker.toMap());

  @override
  Future<void> deleteWorker(String workerId) =>
      _firestore.collection('workers').doc(workerId).delete();
}
