import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../app/theme.dart';
import '../../data/models.dart';
import '../../shared/format.dart';
import '../../shared/widgets.dart';

/// Semua transaksi per bulan, dengan filter jenis, kategori, anggota dan pencarian.
class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  TxnType? _type;
  String? _categoryId;
  String? _memberId;
  String _query = '';

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      body: TxnStream(builder: (context, all) {
        final list = all.where((t) {
          if (t.occurredOn.year != _month.year || t.occurredOn.month != _month.month) return false;
          if (_type != null && t.type != _type) return false;
          if (_categoryId != null && t.categoryId != _categoryId) return false;
          if (_memberId != null && t.createdBy != _memberId) return false;
          if (_query.isNotEmpty && !(t.note ?? '').toLowerCase().contains(_query)) return false;
          return true;
        }).toList();

        final byDay = <DateTime, List<Txn>>{};
        for (final t in list) {
          byDay.putIfAbsent(dateOnly(t.occurredOn), () => []).add(t);
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            Row(
              children: [
                IconButton(tooltip: 'Bulan sebelumnya', onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: Text(monthLabel(_month),
                      textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                IconButton(tooltip: 'Bulan berikutnya', onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
              ],
            ),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari catatan',
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filter<TxnType?>('Jenis', _type, {
                    null: 'Semua jenis',
                    TxnType.expense: 'Pengeluaran',
                    TxnType.income: 'Pemasukan',
                  }, (v) => setState(() {
                        _type = v;
                        _categoryId = null;
                      })),
                  _filter<String?>('Kategori', _categoryId, {
                    null: 'Semua kategori',
                    for (final c in session.categories.where((c) => _type == null || c.type == _type)) c.id: c.name,
                  }, (v) => setState(() => _categoryId = v)),
                  _filter<String?>('Anggota', _memberId, {
                    null: 'Semua anggota',
                    ...session.memberNames,
                  }, (v) => setState(() => _memberId = v)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (list.isEmpty) const EmptyState('Tidak ada transaksi untuk filter ini.'),
            for (final entry in byDay.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                child: Row(
                  children: [
                    Expanded(child: Text(dayLabel(entry.key), style: const TextStyle(fontSize: 13, color: DommiColors.muted))),
                    Text(
                      rupiah(entry.value.fold<int>(0, (a, t) => a + t.signed).abs()),
                      style: const TextStyle(fontSize: 13, color: DommiColors.muted),
                    ),
                  ],
                ),
              ),
              Card(
                child: Column(children: [for (final t in entry.value) TxnTile(txn: t, showDate: false)]),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _filter<T>(String label, T value, Map<T, String> options, ValueChanged<T> onPick) {
    final active = value != null;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<T>(
        tooltip: label,
        onSelected: onPick,
        itemBuilder: (_) => [
          for (final e in options.entries) PopupMenuItem<T>(value: e.key, child: Text(e.value)),
        ],
        child: Chip(
          label: Text(active ? options[value] ?? label : label),
          backgroundColor: active ? DommiColors.soft : Colors.white,
          side: BorderSide(color: active ? DommiColors.accent : DommiColors.line),
          deleteIcon: const Icon(Icons.arrow_drop_down),
          onDeleted: null,
        ),
      ),
    );
  }
}
