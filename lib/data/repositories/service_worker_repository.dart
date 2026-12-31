import '../models/service_worker.dart';

abstract interface class ServiceWorkerRepository {
  Future<List<ServiceWorker>> getWorkers();

  Future<void> addWorker(ServiceWorker worker);

  Future<void> updateWorker(ServiceWorker worker);

  Future<void> deleteWorker(String workerId);
}
