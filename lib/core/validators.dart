/// أدوات تحقق موحّدة لنماذج الطلبات (الرقم القومي المصري، الموبايل المصري، إلخ).
class AppValidators {
  AppValidators._();

  /// يتحقق من صيغة الرقم القومي المصري (14 رقمًا، يبدأ بـ 2 أو 3، وشهر/يوم صحيحان).
  static String? validateEgyptianNationalId(String? value) {
    final cleaned = (value ?? '').trim();
    if (cleaned.isEmpty) return 'أدخل الرقم القومي';
    if (!RegExp(r'^\d{14}$').hasMatch(cleaned)) {
      return 'الرقم القومي يجب أن يتكون من 14 رقمًا';
    }
    final centuryDigit = cleaned[0];
    if (centuryDigit != '2' && centuryDigit != '3') {
      return 'صيغة الرقم القومي المصري غير صحيحة';
    }
    final month = int.tryParse(cleaned.substring(3, 5)) ?? 0;
    final day = int.tryParse(cleaned.substring(5, 7)) ?? 0;
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return 'تاريخ الميلاد داخل الرقم القومي غير صحيح';
    }
    final yearPrefix = centuryDigit == '2' ? 1900 : 2000;
    final year = yearPrefix + (int.tryParse(cleaned.substring(1, 3)) ?? 0);
    final parsed = DateTime(year, month, day);
    if (parsed.month != month || parsed.day != day) {
      return 'تاريخ الميلاد داخل الرقم القومي غير صحيح';
    }
    return null;
  }

  /// يحاول استخراج تاريخ الميلاد من الرقم القومي المصري الصحيح.
  static DateTime? extractDobFromNationalId(String value) {
    if (validateEgyptianNationalId(value) != null) return null;
    final centuryDigit = value[0];
    final year = (centuryDigit == '2' ? 1900 : 2000) +
        int.parse(value.substring(1, 3));
    final month = int.parse(value.substring(3, 5));
    final day = int.parse(value.substring(5, 7));
    return DateTime(year, month, day);
  }

  /// يتحقق من صيغة رقم الموبايل المصري: 010/011/012/015 متبوعًا بـ 8 أرقام
  /// (يدعم +20 أو 0020 أو المسافات والشرطات).
  static String? validateEgyptianMobile(String? value) {
    final cleaned = (value ?? '').trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) return 'أدخل رقم الموبايل';
    if (!RegExp(r'^(?:\+20|0020|20|0)?1[0125]\d{8}$').hasMatch(cleaned)) {
      return 'أدخل رقم موبايل مصري صحيح (مثال: 01012345678)';
    }
    return null;
  }

  /// يتحقق من عدد صحيح موجب (الحد الأدنى 1).
  static String? validatePositiveInt(String? value, {int min = 1}) {
    final cleaned = (value ?? '').trim();
    if (cleaned.isEmpty) return 'أدخل عدد الشهادات';
    final number = int.tryParse(cleaned);
    if (number == null || number < min) {
      return 'يجب إدخال عدد صحيح لا يقل عن $min';
    }
    return null;
  }

  static String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
