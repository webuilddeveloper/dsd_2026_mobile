import 'package:dsd/blank_page/appbar.dart';
import 'package:dsd/calendar/calendar_source.dart';
import 'package:dsd/shared/app_strings.dart';
import 'package:dsd/shared/locale_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class CalendarDetail extends StatelessWidget {
  final CalendarEvent event;
  const CalendarDetail({super.key, required this.event});

  Future<void> _openLink(BuildContext context, Uri uri, bool thai) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Keep the schedule visible if the browser cannot open.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(thai ? 'ไม่สามารถเปิดลิงก์ได้' : 'Unable to open link'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thai = context.watch<LocaleProvider>().locale.languageCode == 'th';
    final language = AppStrings.of(context);
    final end = event.end;
    final registration = event.registrationUri;
    final date = calendarDate(event.start, thai);
    return Scaffold(
      appBar: appBar(
        title: language.calendar,
        rightBtn: false,
        backAction: () => Navigator.pop(context),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            event.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            end == null || end == event.start
                ? date
                : '$date – ${calendarDate(end, thai)}',
          ),
          if (event.department.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(event.department),
          ],
          const Divider(height: 32),
          if (event.hours.isNotEmpty) Text('${event.hours} ${language.hours}'),
          if (event.format.isNotEmpty)
            Text(thai ? 'รูปแบบ ${event.format}' : 'Format ${event.format}'),
          if (event.round.isNotEmpty)
            Text(thai ? 'รุ่นที่ ${event.round}' : 'Session ${event.round}'),
          if (registration == null && event.status.isNotEmpty)
            Text(event.status),
          if (registration != null)
            FilledButton.icon(
              onPressed: () => _openLink(context, registration, thai),
              icon: const Icon(Icons.open_in_new),
              label: Text(
                thai ? 'สมัครบนเว็บไซต์กรมฯ' : 'Apply on the DSD website',
              ),
            ),
          TextButton(
            onPressed: () => _openLink(context, event.category.sourceUri, thai),
            child: Text(
              thai
                  ? 'ดูกำหนดการบนเว็บไซต์กรมฯ'
                  : 'View schedule on the DSD website',
            ),
          ),
        ],
      ),
    );
  }
}
