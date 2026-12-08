import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/event.dart';

class GuestLoadingView extends StatelessWidget {
  const GuestLoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(),
        SizedBox(height: 12),
        Text('جارٍ تحميل البيانات...'),
      ],
    ),
  );
}

class GuestEmptyView extends StatelessWidget {
  const GuestEmptyView({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(message, textAlign: TextAlign.center),
    ),
  );
}

class GuestErrorView extends StatelessWidget {
  const GuestErrorView({super.key});

  @override
  Widget build(BuildContext context) => const GuestEmptyView(
    message: 'تعذّر تحميل البيانات. يرجى المحاولة مرة أخرى.',
  );
}

Color eventColor(DiwanEventType type) => switch (type) {
  DiwanEventType.death => AppColors.shmaghRed,
  DiwanEventType.party => AppColors.oliveGreen,
  DiwanEventType.other => AppColors.charcoal,
};

String remainingTimeAr(DateTime endAt) {
  final remaining = endAt.difference(DateTime.now());
  if (remaining.isNegative || remaining.inSeconds == 0) return 'انتهى';

  final days = remaining.inDays;
  final hours = remaining.inHours.remainder(24);
  final minutes = remaining.inMinutes.remainder(60);
  if (days > 0) return '${arabicDigits(days)} يوم و${arabicDigits(hours)} ساعة';
  if (remaining.inHours > 0) {
    return '${arabicDigits(remaining.inHours)} ساعة و${arabicDigits(minutes)} دقيقة';
  }
  final roundedMinutes = remaining.inMinutes == 0 ? 1 : remaining.inMinutes;
  return '${arabicDigits(roundedMinutes)} دقيقة';
}

String formatDateTimeAr(BuildContext context, DateTime dateTime) {
  final localDateTime = dateTime.toLocal();
  final localizations = MaterialLocalizations.of(context);
  final time = localizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(localDateTime),
  );
  return '${localizations.formatFullDate(localDateTime)}، $time';
}

String arabicDigits(num number) => number
    .toString()
    .replaceAll('0', '٠')
    .replaceAll('1', '١')
    .replaceAll('2', '٢')
    .replaceAll('3', '٣')
    .replaceAll('4', '٤')
    .replaceAll('5', '٥')
    .replaceAll('6', '٦')
    .replaceAll('7', '٧')
    .replaceAll('8', '٨')
    .replaceAll('9', '٩');
