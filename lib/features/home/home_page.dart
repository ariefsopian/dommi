import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../app/theme.dart';
import '../../data/models.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final now = DateTime.now();

    return TxnStream(builder: (context, txns) {
      final month = txns.where((t) => t.occurredOn.year == now.year && t.occurredOn.month == now.month);
      final income = month.where((t) => t.type == TxnType.income).fold<int>(0, (a, t) => a + t.amount);
      final expense = month.where((t) => t.type == TxnType.expense).fold<int>(0, (a, t) => a + t.amount);

      final today = dateOnly(now);
      final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
      final daily = {
        for (final d in days)
          d: txns
              .where((t) => t.type == TxnType.expense && dateOnly(t.occurredOn) == d)
              .fold<int>(0, (a, t) => a + t.amount),
      };
      final weekTotal = daily.values.fold<int>(0, (a, v) => a + v);
      final maxDay = daily.values.fold<int>(1, (a, v) => v > a ? v : a);

      return ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(
            familyName: session.family!.name,
            month: monthLabel(now),
            balance: income - expense,
            income: income,
            expense: expense,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle('Pengeluaran 7 hari terakhir',
                    trailing: Text(rupiah(weekTotal), style: const TextStyle(color: DommiColors.muted, fontSize: 12))),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      height: 80,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final d in days)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Tooltip(
                                      message: rupiah(daily[d]!),
                                      child: Container(
                                        height: 4 + 50 * daily[d]! / maxDay,
                                        decoration: BoxDecoration(
                                          color: d == today ? DommiColors.primary : DommiColors.softer,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(DateFormat('E', 'id_ID').format(d),
                                        style: const TextStyle(fontSize: 11, color: DommiColors.muted)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SectionTitle('Transaksi terakhir',
                    trailing: TextButton(onPressed: () => context.go('/transaksi'), child: const Text('Lihat semua'))),
                Card(
                  child: txns.isEmpty
                      ? const EmptyState('Belum ada transaksi. Tekan tombol + untuk mencatat yang pertama.')
                      : Column(children: [for (final t in txns.take(5)) TxnTile(txn: t)]),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.familyName,
    required this.month,
    required this.balance,
    required this.income,
    required this.expense,
  });

  final String familyName;
  final String month;
  final int balance;
  final int income;
  final int expense;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: DommiColors.soft,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Dommi · $familyName', style: const TextStyle(fontSize: 13, color: DommiColors.primary)),
          Text(month, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: DommiColors.deepText)),
          const SizedBox(height: 16),
          const Text('Sisa bulan ini', style: TextStyle(fontSize: 13, color: DommiColors.primary)),
          Text(
            '${balance < 0 ? '- ' : ''}${rupiah(balance.abs())}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: balance < 0 ? DommiColors.expense : DommiColors.deepText,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _Stat(label: 'Pemasukan', value: rupiah(income))),
              const SizedBox(width: 12),
              Expanded(child: _Stat(label: 'Pengeluaran', value: rupiah(expense))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: DommiColors.primary)),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: DommiColors.deepText)),
            ),
          ],
        ),
      );
}
