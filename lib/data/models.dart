enum TxnType {
  income('income', 'Pemasukan'),
  expense('expense', 'Pengeluaran');

  const TxnType(this.value, this.label);
  final String value;
  final String label;

  static TxnType parse(String v) => v == 'income' ? income : expense;
}

class Family {
  Family({required this.id, required this.name, required this.inviteCode, required this.role});

  final String id;
  final String name;
  final String inviteCode;
  final String role;

  factory Family.fromRow(Map<String, dynamic> row) {
    final f = row['families'] as Map<String, dynamic>;
    return Family(
      id: f['id'] as String,
      name: f['name'] as String,
      inviteCode: f['invite_code'] as String,
      role: row['role'] as String,
    );
  }
}

class Category {
  Category({
    required this.id,
    required this.type,
    required this.name,
    required this.sortOrder,
    required this.isHidden,
  });

  final String id;
  final TxnType type;
  final String name;
  final int sortOrder;
  final bool isHidden;

  /// Dua huruf untuk ikon bulat, mis. "Makan & Minum" -> "MM".
  String get initials {
    final words = name
        .split(RegExp(r'[\s/&]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase();
    return name.substring(0, name.length < 2 ? name.length : 2).toUpperCase();
  }

  factory Category.fromRow(Map<String, dynamic> r) => Category(
        id: r['id'] as String,
        type: TxnType.parse(r['type'] as String),
        name: r['name'] as String,
        sortOrder: (r['sort_order'] as num?)?.toInt() ?? 0,
        isHidden: r['is_hidden'] as bool? ?? false,
      );
}

class Txn {
  Txn({
    required this.id,
    required this.familyId,
    required this.categoryId,
    required this.type,
    required this.amount,
    required this.occurredOn,
    required this.note,
    required this.createdBy,
  });

  final String id;
  final String familyId;
  final String categoryId;
  final TxnType type;
  final int amount;
  final DateTime occurredOn;
  final String? note;
  final String createdBy;

  /// Nilai bertanda: pemasukan positif, pengeluaran negatif.
  int get signed => type == TxnType.income ? amount : -amount;

  factory Txn.fromRow(Map<String, dynamic> r) => Txn(
        id: r['id'] as String,
        familyId: r['family_id'] as String,
        categoryId: r['category_id'] as String,
        type: TxnType.parse(r['type'] as String),
        amount: (r['amount'] as num).toInt(),
        occurredOn: DateTime.parse(r['occurred_on'] as String),
        note: r['note'] as String?,
        createdBy: r['created_by'] as String,
      );
}
