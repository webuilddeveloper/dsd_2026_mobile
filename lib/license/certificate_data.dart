const certificateIdFields = {'1': 'traningId', '2': 'testingId', '3': 'formId'};

String? certificateText(Object? value) {
  if (value is! String && value is! num) return null;
  final text = value.toString().trim();
  return text.isEmpty || text.toLowerCase() == 'null' ? null : text;
}

List<Map<String, dynamic>> certificateRows(Object? data) {
  if (data == null) return [];
  if (data is! List) throw const FormatException('Invalid certificate list');
  return data.whereType<Map<String, dynamic>>().toList();
}

String? certificatePdfUrl(Map<String, dynamic>? row) {
  for (final field in ['pathCer', 'pathCert']) {
    final value = certificateText(row?[field]);
    if (value == null) continue;
    final uri = Uri.tryParse(value);
    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty) {
      return uri.toString();
    }
  }
  return null;
}
