import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
final _plain = NumberFormat.decimalPattern('id_ID');

/// 8500000 -> "Rp 8.500.000"
String rupiah(int amount) => _rupiah.format(amount);

/// 8500000 -> "8.500.000"
String thousands(int amount) => _plain.format(amount);

/// "8.500.000" -> 8500000
int parseAmount(String text) =>
    int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

String dayLabel(DateTime d) => DateFormat('EEEE, d MMM yyyy', 'id_ID').format(d);
String shortDate(DateTime d) => DateFormat('d MMM', 'id_ID').format(d);
String monthLabel(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Awal minggu (Senin), sesuai keputusan desain.
DateTime startOfWeek(DateTime d) =>
    dateOnly(d).subtract(Duration(days: d.weekday - DateTime.monday));

/// Format input nominal dengan titik ribuan saat diketik.
class ThousandsInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final value = int.parse(digits.length > 15 ? digits.substring(0, 15) : digits);
    final text = thousands(value);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
