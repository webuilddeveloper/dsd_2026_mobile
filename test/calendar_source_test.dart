import 'dart:convert';

import 'package:dsd/calendar/calendar_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String table(int columns, String rows, {String? next}) => '''
<table class="table table-secondary fixed">
  <thead><tr>${List.filled(columns, '<th></th>').join()}</tr></thead>
  <tbody>$rows</tbody>
</table>
<ul class="pagination"><li ${next == null ? 'class="disabled"' : ''}>
  <a href="${next ?? 'javascript:;'}" aria-label="Next">Next</a>
</li></ul>
''';

String row(List<String> cells) =>
    '<tr>${cells.map((cell) => '<td>$cell</td>').join()}</tr>';

http.Response htmlResponse(String html) =>
    http.Response.bytes(utf8.encode(html), 200);

void main() {
  test('reads both schedules and follows pagination', () async {
    final requests = <String>[];
    final source = CalendarSource(
      client: MockClient((request) async {
        requests.add(
          request.url.path +
              (request.url.hasQuery ? '?${request.url.query}' : ''),
        );
        if (request.url.path.endsWith('/ListTesting')) {
          return htmlResponse(
            table(
              6,
              row([
                '1',
                'ช่างไฟฟ้า &amp; ระบบควบคุม',
                '3',
                '8 ธ.ค. 2569',
                'ศูนย์ทดสอบ',
                '<a href="/DSD/EserviceWebRegister/SkillCard?TESTING_ID=001">สมัคร</a>',
              ]),
            ),
          );
        }
        if (request.url.queryParameters['page'] == '2') {
          return htmlResponse(
            table(
              8,
              row([
                '25',
                'ระบบอัตโนมัติ',
                '30',
                'ปกติ',
                '4 มกราคม 2570',
                '8 มกราคม 2570',
                'ศูนย์ฝึก',
                'เต็ม',
              ]),
            ),
          );
        }
        return htmlResponse(
          table(
            8,
            row([
              '1',
              ' การฝึก&nbsp;ช่าง ',
              '18',
              'ออนไลน์',
              '7 ธันวาคม 2569',
              '10 ธันวาคม 2569',
              'ศูนย์ฝึก',
              '<a href="/DSD/EserviceWebRegister/TrainSkillCard?PERIOD=18&amp;TRAINING_ID=001">สมัคร</a>',
            ]),
            next: '/DSD/Intro/ListTraining?page=2',
          ),
        );
      }),
    );
    addTearDown(source.close);

    final events = await source.readEvents();
    expect(requests.toSet(), {
      '/DSD/Intro/ListTraining',
      '/DSD/Intro/ListTraining?page=2',
      '/DSD/Intro/ListTesting',
    });
    expect(events.map((event) => event.category.id), [2, 3, 2]);
    final training = events.first;
    expect(training.title, 'การฝึก ช่าง');
    expect(training.start, DateTime(2026, 12, 7));
    expect(training.end, DateTime(2026, 12, 10));
    expect(training.department, 'ศูนย์ฝึก');
    expect(training.hours, '18');
    expect(training.format, 'ออนไลน์');
    expect(training.registrationUri?.host, 'www.dsd.go.th');
    expect(training.registrationUri?.queryParameters['TRAINING_ID'], '001');

    final testing = events[1];
    expect(testing.title, 'ช่างไฟฟ้า & ระบบควบคุม');
    expect(testing.start, DateTime(2026, 12, 8));
    expect(testing.end, isNull);
    expect(testing.round, '3');
    expect(testing.registrationUri?.queryParameters['TESTING_ID'], '001');
    expect(events.last.start, DateTime(2027, 1, 4));
    expect(events.last.registrationUri, isNull);
    expect(events.last.status, 'เต็ม');
    expect(calendarDate(events.last.start, true), '4 มกราคม 2570');
  });

  test('accepts empty schedules', () async {
    final source = CalendarSource(
      client: MockClient(
        (request) async => htmlResponse(
          request.url.path.endsWith('/ListTesting')
              ? table(6, '<tr><td colspan="6">ไม่พบข้อมูล</td></tr>')
              : table(8, ''),
        ),
      ),
    );
    addTearDown(source.close);
    expect(await source.readEvents(), isEmpty);
  });

  test('reports unexpected markup', () async {
    final source = CalendarSource(
      client: MockClient(
        (_) async => htmlResponse('<html>Access denied</html>'),
      ),
    );
    addTearDown(source.close);
    await expectLater(source.readEvents(), throwsFormatException);
  });

  test('reports an unavailable schedule page', () async {
    final source = CalendarSource(
      client: MockClient(
        (request) async =>
            request.url.hasQuery
                ? http.Response('unavailable', 503)
                : htmlResponse(
                  request.url.path.endsWith('/ListTesting')
                      ? table(6, '')
                      : table(8, '', next: '?page=2'),
                ),
      ),
    );
    addTearDown(source.close);
    await expectLater(source.readEvents(), throwsStateError);
  });
}
