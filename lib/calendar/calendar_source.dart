import 'dart:convert';

import 'package:dsd/blank_page/format.dart' show thaiMonthNames;
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;

class CalendarCategory {
  final int id;
  final String title;
  final String titleEN;
  final String path;
  const CalendarCategory(this.id, this.title, this.titleEN, this.path);

  Uri get sourceUri => Uri.https('www.dsd.go.th', '/DSD/Intro/$path');
}

const calendarCategories = [
  CalendarCategory(2, 'การฝึกอบรม', 'Training schedule', 'ListTraining'),
  CalendarCategory(
    3,
    'การทดสอบมาตรฐานฝีมือแรงงาน',
    'Skill standard tests',
    'ListTesting',
  ),
];

class CalendarEvent {
  final String id;
  final CalendarCategory category;
  final String title;
  final DateTime start;
  final DateTime? end;
  final String department;
  final String hours;
  final String format;
  final String round;
  final String status;
  final Uri? registrationUri;

  const CalendarEvent({
    required this.id,
    required this.category,
    required this.title,
    required this.start,
    this.end,
    this.department = '',
    this.hours = '',
    this.format = '',
    this.round = '',
    this.status = '',
    this.registrationUri,
  });
}

class CalendarSource {
  final http.Client _client;
  CalendarSource({http.Client? client}) : _client = client ?? http.Client();

  void close() => _client.close();

  Future<List<CalendarEvent>> readEvents() async {
    final groups = await Future.wait(calendarCategories.map(_readCategory));
    return groups.expand((group) => group).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  Future<List<CalendarEvent>> _readCategory(CalendarCategory category) async {
    final events = <CalendarEvent>[];
    final visited = <Uri>{};
    Uri? page = category.sourceUri;
    while (page != null) {
      if (!visited.add(page)) {
        throw const FormatException('DSD schedule pagination loop');
      }
      final response = await _client
          .get(page)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        throw StateError('DSD schedule HTTP ${response.statusCode}');
      }
      final result = _parsePage(
        utf8.decode(response.bodyBytes),
        category,
        page,
      );
      events.addAll(result.events);
      page = result.next;
    }
    return events;
  }

  static ({List<CalendarEvent> events, Uri? next}) _parsePage(
    String source,
    CalendarCategory category,
    Uri page,
  ) {
    final document = html.parse(source);
    final training = category.id == 2;
    final expectedColumns = training ? 8 : 6;
    final table = document.querySelector('table.table.fixed');
    if (table == null ||
        table.querySelectorAll('thead th').length != expectedColumns) {
      throw const FormatException('DSD schedule markup changed');
    }

    final events = <CalendarEvent>[];
    for (final row in table.querySelectorAll('tbody tr')) {
      final cells = row.querySelectorAll('td');
      if (cells.length == 1 &&
          (row.text.contains('ไม่พบ') || row.text.contains('ไม่มี'))) {
        continue;
      }
      if (cells.length != expectedColumns) {
        throw const FormatException('Unexpected DSD schedule row');
      }
      final values = cells.map((cell) => _cleanText(cell.text)).toList();
      final start = _parseDate(values[training ? 4 : 3]);
      final end =
          training && values[5].isNotEmpty ? _parseDate(values[5]) : null;
      final link = cells.last.querySelector('a[href]')?.attributes['href'];
      final registration = link == null ? null : page.resolve(link);
      events.add(
        CalendarEvent(
          id: values[0],
          category: category,
          title: values[1],
          start: start,
          end: end,
          department: values[training ? 6 : 4],
          hours: training ? values[2] : '',
          format: training ? values[3] : '',
          round: training ? '' : values[2],
          status: values.last,
          registrationUri:
              registration != null &&
                      (registration.scheme == 'https' ||
                          registration.scheme == 'http') &&
                      registration.host.isNotEmpty
                  ? registration
                  : null,
        ),
      );
    }

    final nextLink =
        document
            .querySelector('.pagination li:not(.disabled) a[aria-label="Next"]')
            ?.attributes['href'];
    final next = nextLink == null ? null : page.resolve(nextLink);
    if (next != null &&
        (next.origin != category.sourceUri.origin ||
            next.path != category.sourceUri.path ||
            int.tryParse(next.queryParameters['page'] ?? '') == null)) {
      throw const FormatException('Unexpected DSD schedule pagination link');
    }
    return (events: events, next: next);
  }

  static String _cleanText(String text) =>
      text.replaceAll(RegExp(r'[\s\u00a0]+'), ' ').trim();

  static DateTime _parseDate(String value) {
    const shortMonths = [
      'มค',
      'กพ',
      'มีค',
      'เมย',
      'พค',
      'มิย',
      'กค',
      'สค',
      'กย',
      'ตค',
      'พย',
      'ธค',
    ];
    final parts = value.replaceAll('.', '').split(' ');
    if (parts.length != 3) throw FormatException('Invalid DSD date', value);
    final day = int.tryParse(parts[0]);
    final year = int.tryParse(parts[2]);
    final name = parts[1];
    final fullMonth = thaiMonthNames.indexOf(name);
    final month = (fullMonth >= 0 ? fullMonth : shortMonths.indexOf(name)) + 1;
    if (day == null || year == null || month == 0) {
      throw FormatException('Invalid DSD date', value);
    }
    final date = DateTime(year >= 2400 ? year - 543 : year, month, day);
    if (date.day != day || date.month != month) {
      throw FormatException('Invalid DSD date', value);
    }
    return date;
  }
}

String calendarDate(DateTime date, bool thai, {bool monthOnly = false}) {
  const en = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${monthOnly ? '' : '${date.day} '}${(thai ? thaiMonthNames : en)[date.month - 1]} ${date.year + (thai ? 543 : 0)}';
}
