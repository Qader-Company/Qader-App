import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import '../../domain/entities/hiring_item.dart';

/// The app's words for a backend code (`full_time` → "Full Time"). Text
/// that is not a code (the preview's "Remote") comes back as it is.
String hiringCode(BuildContext context, String code) {
  final key = 'offers_code_$code';
  if (key.trExists(context: context)) return key.tr(context: context);
  return [
    for (final word in code.split('_'))
      if (word.isNotEmpty) '${word[0].toUpperCase()}${word.substring(1)}',
  ].join(' ');
}

/// The contract's name as the backend words it, otherwise the app's words
/// for its `contract_type` code (`contract_configuration` can be `null`).
String hiringContract(BuildContext context, String name, String code) =>
    name.isNotEmpty || code.isEmpty ? name : hiringCode(context, code);

/// "15 days", from the API's day count or the preview's text.
String hiringNotice(BuildContext context, HiringOffer offer) {
  if (offer.noticePeriod.isNotEmpty) return offer.noticePeriod;
  final days = offer.noticeDays;
  return days == null ? '' : 'hiring_days_count'.plural(days, context: context);
}

/// "Sunday – Thursday".
String hiringWorkingDays(BuildContext context, HiringOffer offer) =>
    offer.workingDays.isNotEmpty
    ? offer.workingDays
    : hiringDays(context, offer.startDay, offer.endDay);

/// "9:00 AM – 5:00 PM".
String hiringWorkingHours(BuildContext context, HiringOffer offer) =>
    offer.workingHours.isNotEmpty
    ? offer.workingHours
    : hiringHours(context, offer.startTime, offer.endTime);

/// "Sunday – Thursday" from the backend's day codes.
String hiringDays(BuildContext context, String start, String end) {
  final locale = context.locale.toString();
  final days = [
    for (final code in [start, end])
      if (_weekday(code) case final day?) DateFormat.EEEE(locale).format(day),
  ];
  return days.join(' – ');
}

/// "9:00 AM – 5:00 PM" from `HH:mm[:ss]`; empty unless both are times.
String hiringHours(BuildContext context, String? start, String? end) {
  final locale = context.locale.toString();
  final times = [
    for (final time in [start, end])
      if (_time(time) case final value?) DateFormat.jm(locale).format(value),
  ];
  return times.length == 2 ? times.join(' – ') : '';
}

const _weekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// A date on [code]'s weekday (1 January 2024 was a Monday).
DateTime? _weekday(String code) {
  final index = _weekdays.indexOf(code.toLowerCase());
  return index < 0 ? null : DateTime(2024, 1, 1 + index);
}

/// `HH:mm` or `HH:mm:ss` on an arbitrary day.
DateTime? _time(String? raw) {
  final parts = (raw ?? '').split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  return DateTime(2024, 1, 1, hour, minute);
}
