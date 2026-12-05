class Formatters {
  static String money(dynamic value, {String symbol = '¥'}) {
    final v = value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
    final text = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
    return '$symbol$text';
  }

  static String number(dynamic value) {
    final v = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
    if (v >= 10000) return '${(v / 10000).toStringAsFixed(1)}w';
    return '$v';
  }

  static String date(DateTime? time) {
    if (time == null) return '--';
    return '${time.year}-${_two(time.month)}-${_two(time.day)}';
  }

  static String dateTime(DateTime? time) {
    if (time == null) return '--';
    return '${date(time)} ${_two(time.hour)}:${_two(time.minute)}';
  }

  static String remaining(DateTime? target) {
    if (target == null) return '--';
    final diff = target.difference(DateTime.now());
    if (diff.isNegative) return '已开始';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final minutes = diff.inMinutes % 60;
    if (days > 0) return '$days 天 $hours 小时';
    if (hours > 0) return '$hours 小时 $minutes 分';
    return '${diff.inMinutes} 分';
  }

  static String maskPhone(String? phone) {
    if (phone == null || phone.length < 7) return phone ?? '--';
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 4)}';
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
