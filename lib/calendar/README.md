# DSD activity calendar

The Flutter calendar reads the public schedule tables from the Department of
Skill Development.

- [Training schedule](https://www.dsd.go.th/DSD/Intro/ListTraining)
- [Skill standard testing schedule](https://www.dsd.go.th/DSD/Intro/ListTesting)

The source follows each schedule's Next link through the last page and converts
Thai dates into local calendar dates. Events appear on their start dates. The
detail page displays the department, the training date range or testing session,
and the official registration link when the row provides one.

Run the source and calendar tests with:

```
flutter test test/calendar_source_test.dart test/calendar_safe_area_test.dart test/calendar_style_test.dart
```
