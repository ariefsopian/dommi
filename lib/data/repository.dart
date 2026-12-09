import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Semua akses data Supabase ada di sini.
class FinanceRepository {
  FinanceRepository(this.db);

  final SupabaseClient db;

  String get _uid => db.auth.currentUser!.id;

  // ---------- Keluarga ----------

  Future<Family?> myFamily() async {
    final row = await db
        .from('family_members')
        .select('role, families(id, name, invite_code)')
        .eq('user_id', _uid)
        .maybeSingle();
    if (row == null || row['families'] == null) return null;
    return Family.fromRow(row);
  }

  Future<void> createFamily(String name) =>
      db.rpc('create_family', params: {'p_name': name});

  Future<void> joinFamily(String code) =>
      db.rpc('join_family', params: {'p_code': code});

  /// user_id -> nama, untuk "dicatat oleh".
  Future<Map<String, String>> memberNames(String familyId) async {
    final members = await db
        .from('family_members')
        .select('user_id')
        .eq('family_id', familyId);
    final ids = [for (final m in members) m['user_id'] as String];
    if (ids.isEmpty) return {};
    final profiles = await db
        .from('profiles')
        .select('id, full_name')
        .inFilter('id', ids);
    return {
      for (final p in profiles) p['id'] as String: p['full_name'] as String,
    };
  }

  // ---------- Kategori ----------

  Future<List<Category>> categories(String familyId) async {
    final rows = await db
        .from('categories')
        .select()
        .eq('family_id', familyId)
        .order('sort_order', ascending: true);
    return rows.map(Category.fromRow).toList();
  }

  // ---------- Transaksi ----------

  Future<List<Txn>> transactions(String familyId) async {
    final rows = await db
        .from('transactions')
        .select()
        .eq('family_id', familyId)
        .order('occurred_on', ascending: false)
        .order('created_at', ascending: false);
    return rows.map(Txn.fromRow).toList();
  }

  /// Daftar transaksi keluarga yang ikut berubah saat pasangan mencatat.
  /// Data awal diambil langsung; Realtime hanya memicu pengambilan ulang,
  /// jadi daftar tetap tampil walau koneksi Realtime gagal.
  Stream<List<Txn>> watchTransactions(String familyId) {
    late final StreamController<List<Txn>> controller;
    RealtimeChannel? channel;
    var closed = false;

    Future<void> load() async {
      try {
        final list = await transactions(familyId);
        if (!closed) controller.add(list);
      } catch (e, st) {
        if (!closed) controller.addError(e, st);
      }
    }

    controller = StreamController<List<Txn>>(
      onListen: () {
        load();
        channel = db
            .channel('transactions:$familyId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'transactions',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'family_id',
                value: familyId,
              ),
              callback: (_) => load(),
            )
            .subscribe();
      },
      onCancel: () async {
        closed = true;
        final c = channel;
        if (c != null) await db.removeChannel(c);
      },
    );
    _refreshers.add(load);
    controller.done.then((_) => _refreshers.remove(load));
    return controller.stream;
  }

  final _refreshers = <Future<void> Function()>{};

  /// Muat ulang semua daftar yang sedang tampil (setelah simpan/hapus).
  Future<void> refreshAll() async {
    for (final r in _refreshers.toList()) {
      await r();
    }
  }

  Future<void> addTransaction({
    required String familyId,
    required String categoryId,
    required TxnType type,
    required int amount,
    required DateTime occurredOn,
    String? note,
  }) =>
      db.from('transactions').insert({
        'family_id': familyId,
        'category_id': categoryId,
        'type': type.value,
        'amount': amount,
        'occurred_on': _isoDate(occurredOn),
        'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
      });

  Future<void> updateTransaction(
    String id, {
    required String categoryId,
    required TxnType type,
    required int amount,
    required DateTime occurredOn,
    String? note,
  }) =>
      db.from('transactions').update({
        'category_id': categoryId,
        'type': type.value,
        'amount': amount,
        'occurred_on': _isoDate(occurredOn),
        'note': (note == null || note.trim().isEmpty) ? null : note.trim(),
      }).eq('id', id);

  Future<void> deleteTransaction(String id) =>
      db.from('transactions').delete().eq('id', id);
}
