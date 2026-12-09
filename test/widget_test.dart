import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:dommi/data/models.dart';
import 'package:dommi/shared/format.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('format rupiah tanpa desimal', () {
    expect(rupiah(8500000), 'Rp 8.500.000');
    expect(thousands(150000), '150.000');
  });

  test('parse nominal dari teks berformat', () {
    expect(parseAmount('8.500.000'), 8500000);
    expect(parseAmount(''), 0);
  });

  test('minggu dimulai hari Senin', () {
    // 9 Des 2026 adalah Rabu
    expect(startOfWeek(DateTime(2026, 12, 9)), DateTime(2026, 12, 7));
    expect(startOfWeek(DateTime(2026, 12, 13)), DateTime(2026, 12, 7));
  });

  test('inisial kategori', () {
    Category c(String n) => Category(id: '1', type: TxnType.expense, name: n, sortOrder: 0, isHidden: false);
    expect(c('Makan & Minum').initials, 'MM');
    expect(c('Gaji').initials, 'GA');
    expect(c('Usaha / Sampingan').initials, 'US');
  });

  test('nilai bertanda', () {
    Txn t(TxnType type) => Txn(
          id: '1', familyId: 'f', categoryId: 'c', type: type, amount: 1000,
          occurredOn: DateTime(2026, 12, 9), note: null, createdBy: 'u');
    expect(t(TxnType.income).signed, 1000);
    expect(t(TxnType.expense).signed, -1000);
  });
}
