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
        .order('sort_order');
    return rows.map(Category.fromRow).toList();
  }

  // ---------- Transaksi ----------

  /// Daftar transaksi keluarga yang ikut berubah saat pasangan mencatat.
  Stream<List<Txn>> watchTransactions(String familyId) => db
      .from('transactions')
      .stream(primaryKey: ['id'])
      .eq('family_id', familyId)
      .order('occurred_on', ascending: false)
      .map((rows) => rows.map(Txn.fromRow).toList());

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
