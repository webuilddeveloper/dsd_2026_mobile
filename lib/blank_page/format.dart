// ignore_for_file: depend_on_referenced_packages

import 'package:intl/intl.dart';

const thaiMonthNames = [
  'มกราคม',
  'กุมภาพันธ์',
  'มีนาคม',
  'เมษายน',
  'พฤษภาคม',
  'มิถุนายน',
  'กรกฎาคม',
  'สิงหาคม',
  'กันยายน',
  'ตุลาคม',
  'พฤศจิกายน',
  'ธันวาคม',
];

String formatScheduleDate(Object? value) {
  final text = value?.toString().trim() ?? '';
  final iso = RegExp(r'^(\d{4})-?(\d{2})-?(\d{2})(?=$|[T ])').firstMatch(text);
  final numeric = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(text);
  if (iso == null && numeric == null) return '-';
  final year = int.parse(iso?.group(1) ?? numeric!.group(3)!);
  final month = int.parse(iso?.group(2) ?? numeric!.group(2)!);
  final day = int.parse(iso?.group(3) ?? numeric!.group(1)!);
  final date = DateTime(year >= 2400 ? year - 543 : year, month, day);
  if (date.day != day || date.month != month) return '-';
  return '$day ${thaiMonthNames[month - 1]} ${date.year + 543}';
}

String formatDate(String? dateString) {
  // null / empty
  if (dateString == null || dateString.trim().isEmpty) {
    return '-';
  }

  try {
    DateTime? dateTime;

    if (dateString.contains('-')) {
      // เช่น 2026-01-16
      dateTime = DateTime.tryParse(dateString);
    } else if (dateString.length == 8) {
      // เช่น 20260116
      final year = int.tryParse(dateString.substring(0, 4));
      final month = int.tryParse(dateString.substring(4, 6));
      final day = int.tryParse(dateString.substring(6, 8));

      if (year != null && month != null && day != null) {
        dateTime = DateTime(year, month, day);
      }
    }

    // parse ไม่ได้
    if (dateTime == null) {
      return '-';
    }

    return DateFormat('dd/MM/yyyy').format(dateTime);
  } catch (e) {
    return '-';
  }
}

dateStringToDate(String date) {
  var year = date.substring(0, 4);
  var month = date.substring(4, 6);
  var day = date.substring(6, 8);

  return day + '-' + month + '-' + year;
}
