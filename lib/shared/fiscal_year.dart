/// Returns the Thai fiscal year (ปีงบประมาณไทย, B.E.) as a 4-digit string.
///
/// The Thai fiscal year runs from October 1 through September 30.
/// For example, October 1, 2026 (1 ต.ค. 2569) through September 30, 2027
/// (30 ก.ย. 2570) belongs to fiscal year `2570`.
String currentThaiFiscalYear([DateTime? now]) {
  final date = now ?? DateTime.now();
  final buddhistYear = date.year + 543;
  final fiscalYear = date.month >= 10 ? buddhistYear + 1 : buddhistYear;
  return fiscalYear.toString();
}
