import 'package:flutter/material.dart';

class DiwanService {
  const DiwanService(this.id, this.nameAr, this.icon);

  final String id;
  final String nameAr;
  final IconData icon;
}

const diwanServices = <DiwanService>[
  DiwanService('painter', 'دهين', Icons.format_paint_outlined),
  DiwanService('mechanic', 'ميكانيكي', Icons.build_outlined),
  DiwanService('tiler', 'بليط', Icons.grid_view_outlined),
  DiwanService('barber', 'قصير', Icons.content_cut_outlined),
  DiwanService('brick_worker', 'عامل طوب', Icons.foundation_outlined),
  DiwanService('blacksmith', 'حداد', Icons.hardware_outlined),
  DiwanService('plasterer', 'مساح', Icons.layers_outlined),
];

DiwanService? serviceById(String id) {
  for (final service in diwanServices) {
    if (service.id == id) return service;
  }
  return null;
}
