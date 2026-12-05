class Formatters {
  static String money(dynamic value, {String symbol = '¥'}) {
    final v = value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    final text = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return '$symbol$text';
  }

  static String date(DateTime? time) {
    if (time == null) return '--';
    return '${time.year}-${_two(time.month)}-${_two(time.day)}';
  }

  static String dateTime(DateTime? time) {
    if (time == null) return '--';
    return '${date(time)} ${_two(time.hour)}:${_two(time.minute)}';
  }

  static String apiDateTime(DateTime time) {
    return '${time.year}-${_two(time.month)}-${_two(time.day)} ${_two(time.hour)}:${_two(time.minute)}:${_two(time.second)}';
  }

  static String maskPhone(String? phone) {
    if (phone == null || phone.length < 7) return phone ?? '--';
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 4)}';
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
