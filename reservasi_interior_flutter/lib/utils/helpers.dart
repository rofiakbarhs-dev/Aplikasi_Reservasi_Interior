import 'package:intl/intl.dart';

class AppHelpers {
  // Format currency to Rupiah
  static String formatRupiah(dynamic amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount is String ? int.tryParse(amount) ?? 0 : amount);
  }

  // Format date: 2026-05-14 -> 14 Mei 2026
  static String formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  // Format date short: 2026-05-14 -> 14 Mei '26
  static String formatDateShort(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  // Format time: 08:00:00 -> 08:00
  static String formatTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return '-';
    if (timeStr.length >= 5) return timeStr.substring(0, 5);
    return timeStr;
  }

  // Format datetime: 2026-05-14T08:00:00 -> 14 Mei 2026, 08:00
  static String formatDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  // Get day name in Indonesian
  static String getDayName(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('EEEE', 'id_ID').format(date);
    } catch (e) {
      return '';
    }
  }

  // Get short day name: Sen, Sel, Rab, etc.
  static String getShortDayName(DateTime date) {
    const days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    return days[date.weekday % 7];
  }

  // Get month name in Indonesian
  static String getMonthName(int month) {
    const months = [
      '', 'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    return months[month];
  }
}