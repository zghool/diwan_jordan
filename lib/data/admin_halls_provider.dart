import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/hall.dart';
import 'providers.dart';

final mainAdminHallsProvider = FutureProvider<List<Hall>>((ref) async {
  final hallRepository = ref.watch(hallRepositoryProvider);
  final createdHalls = ref.watch(createdHallsProvider);
  final savedHalls = await hallRepository.getHalls();
  final combined = [...savedHalls, ...createdHalls];
  return {for (final hall in combined) hall.id: hall}.values.toList();
});
