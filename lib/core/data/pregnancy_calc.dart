/// حسبة الحمل من أول يوم بآخر دورة (LMP).
/// قاعدة معروفة: موعد الولادة المتوقع = آخر دورة + 280 يوم. كل الأرقام تقديرية.
class PregnancyCalc {
  PregnancyCalc(this.lmp);

  final DateTime lmp;

  static DateTime day(DateTime x) => DateTime(x.year, x.month, x.day);
  static DateTime get today => day(DateTime.now());

  int get totalDays => today.difference(day(lmp)).inDays;
  int get week => (totalDays ~/ 7).clamp(0, 42).toInt();
  int get extraDays => totalDays < 0 ? 0 : totalDays % 7;
  DateTime get dueDate => day(lmp).add(const Duration(days: 280));
  int get daysLeft => day(dueDate).difference(today).inDays;

  /// من أسبوع معروف (من القابلة أو السونار) → تاريخ آخر دورة تقريبي
  static DateTime fromWeek(int week, [int days = 0]) => today.subtract(Duration(days: week * 7 + days));

  /// من موعد الولادة المتوقع → تاريخ آخر دورة
  static DateTime fromDueDate(DateTime due) => day(due).subtract(const Duration(days: 280));

  /// null = التاريخ منطقي
  static String? validate(DateTime lmp) {
    final days = today.difference(day(lmp)).inDays;
    if (days < 0) return 'التاريخ بالمستقبل، تأكدي منه';
    if (days > 42 * 7) return 'التاريخ أقدم من 42 أسبوع، تأكدي منه';
    return null;
  }

  static const _months = [
    'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران',
    'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
  ];

  static String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  /// "الأسبوع 27 و3 أيام"
  String get weekLabel => extraDays == 0 ? 'الأسبوع $week' : 'الأسبوع $week و$extraDays أيام';
}
