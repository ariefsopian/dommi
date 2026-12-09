import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/session.dart';
import '../app/theme.dart';
import '../data/models.dart';
import 'format.dart';

/// Mendengarkan transaksi keluarga secara langsung (realtime).
class TxnStream extends StatefulWidget {
  const TxnStream({super.key, required this.builder});

  final Widget Function(BuildContext context, List<Txn> txns) builder;

  @override
  State<TxnStream> createState() => _TxnStreamState();
}

class _TxnStreamState extends State<TxnStream> {
  Stream<List<Txn>>? _stream;
  String? _familyId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = SessionScope.of(context);
    final fid = session.family?.id;
    if (fid != null && fid != _familyId) {
      _familyId = fid;
      _stream = session.repo.watchTransactions(fid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Txn>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Gagal memuat transaksi.\n${snap.error}', textAlign: TextAlign.center),
            ),
          );
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        return widget.builder(context, snap.data!);
      },
    );
  }
}

class TxnTile extends StatelessWidget {
  const TxnTile({super.key, required this.txn, this.showDate = true});

  final Txn txn;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final cat = session.categoryById(txn.categoryId);
    final income = txn.type == TxnType.income;
    final fg = income ? DommiColors.primary : DommiColors.expense;
    final bg = income ? DommiColors.soft : DommiColors.expenseSoft;
    final meta = [
      session.nameOf(txn.createdBy),
      if (showDate) shortDate(txn.occurredOn),
      if (txn.note != null) txn.note!,
    ].join(' · ');

    return ListTile(
      onTap: () => context.push('/tambah', extra: txn),
      leading: CircleAvatar(
        backgroundColor: bg,
        foregroundColor: fg,
        child: Text(cat?.initials ?? '?', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      ),
      title: Text(cat?.name ?? 'Kategori', style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${income ? '+' : '-'} ${rupiah(txn.amount)}',
        style: TextStyle(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            ?trailing,
          ],
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: DommiColors.muted)),
      );
}
