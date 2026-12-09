import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../app/theme.dart';
import '../../data/models.dart';
import '../../shared/format.dart';

/// Tambah transaksi baru, atau ubah/hapus jika [existing] diisi.
class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({super.key, this.existing});

  final Txn? existing;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  late TxnType _type = widget.existing?.type ?? TxnType.expense;
  late String? _categoryId = widget.existing?.categoryId;
  late DateTime _date = widget.existing?.occurredOn ?? dateOnly(DateTime.now());
  late final _amount = TextEditingController(
    text: widget.existing == null ? '' : thousands(widget.existing!.amount),
  );
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final session = SessionScope.of(context);
    final amount = parseAmount(_amount.text);
    if (amount <= 0) return _show('Isi nominal terlebih dahulu');
    if (_categoryId == null) return _show('Pilih kategori');

    setState(() => _busy = true);
    try {
      if (_editing) {
        await session.repo.updateTransaction(
          widget.existing!.id,
          categoryId: _categoryId!,
          type: _type,
          amount: amount,
          occurredOn: _date,
          note: _note.text,
        );
      } else {
        await session.repo.addTransaction(
          familyId: session.family!.id,
          categoryId: _categoryId!,
          type: _type,
          amount: amount,
          occurredOn: _date,
          note: _note.text,
        );
      }
      await session.repo.refreshAll();
      if (mounted) context.pop();
    } catch (e) {
      _show('Gagal menyimpan: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Transaksi ini akan hilang untuk semua anggota keluarga.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: DommiColors.expense)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final session = SessionScope.of(context);
    setState(() => _busy = true);
    try {
      await session.repo.deleteTransaction(widget.existing!.id);
      await session.repo.refreshAll();
      if (mounted) context.pop();
    } catch (e) {
      _show('Gagal menghapus: $e');
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final categories = session.categories
        .where((c) => c.type == _type && (!c.isHidden || c.id == _categoryId))
        .toList();
    final amountColor = _type == TxnType.expense ? DommiColors.expense : DommiColors.primary;
    final recorder = session.nameOf(widget.existing?.createdBy ?? session.user!.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Ubah transaksi' : 'Tambah transaksi'),
        actions: [
          if (_editing)
            IconButton(
              tooltip: 'Hapus',
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline, color: DommiColors.expense),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<TxnType>(
            segments: const [
              ButtonSegment(value: TxnType.expense, label: Text('Pengeluaran')),
              ButtonSegment(value: TxnType.income, label: Text('Pemasukan')),
            ],
            selected: {_type},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              _categoryId = null;
            }),
          ),
          const SizedBox(height: 24),
          const Text('Nominal', textAlign: TextAlign.center, style: TextStyle(color: DommiColors.muted)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text('Rp', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: amountColor)),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 48, maxWidth: 260),
                child: IntrinsicWidth(
                  child: TextField(
                    controller: _amount,
                    autofocus: !_editing,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsInputFormatter()],
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: amountColor),
                    decoration: const InputDecoration(
                      hintText: '0',
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text(c.name),
                  selected: c.id == _categoryId,
                  showCheckmark: false,
                  selectedColor: DommiColors.primary,
                  labelStyle: TextStyle(color: c.id == _categoryId ? Colors.white : DommiColors.ink),
                  onSelected: (_) => setState(() => _categoryId = c.id),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Tanggal'),
                    child: Text('${shortDate(_date)} ${_date.year}'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Dicatat oleh', fillColor: Color(0xFFEEF0EC)),
                  child: Text(recorder),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
            textCapitalization: TextCapitalization.sentences,
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: Text(_busy ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
    );
  }
}
