import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PlaceholderMapWidget extends StatelessWidget {
  const PlaceholderMapWidget({required this.lat, required this.lng, super.key});

  final double lat;
  final double lng;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.sandBeige,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_pin, size: 40, color: AppColors.shmaghRed),
          const SizedBox(height: 8),
          const Text('الخريطة ستظهر هنا'),
          const SizedBox(height: 4),
          Text(
            '$lat, $lng',
            style: Theme.of(context).textTheme.bodySmall,
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: 8),
          const FilledButton(onPressed: null, child: Text('فتح في الخرائط')),
        ],
      ),
    ),
  );
}
