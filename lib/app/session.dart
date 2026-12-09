import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models.dart';
import '../data/repository.dart';

/// Status login + keluarga aktif. Router mendengarkan perubahan di sini.
class AppSession extends ChangeNotifier {
  AppSession(this.db) : repo = FinanceRepository(db) {
    _authSub = db.auth.onAuthStateChange.listen((_) => reload());
  }

  final SupabaseClient db;
  final FinanceRepository repo;
  StreamSubscription<AuthState>? _authSub;

  bool loading = true;
  Family? family;
  List<Category> categories = [];
  Map<String, String> memberNames = {};

  User? get user => db.auth.currentUser;

  Category? categoryById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  String nameOf(String userId) {
    if (userId == user?.id) return memberNames[userId] ?? 'Saya';
    return memberNames[userId] ?? 'Anggota';
  }

  /// [quiet] = muat ulang data tanpa menampilkan layar memuat.
  Future<void> reload({bool quiet = false}) async {
    if (!quiet) {
      loading = true;
      notifyListeners();
    }
    try {
      if (user == null) {
        family = null;
        categories = [];
        memberNames = {};
      } else {
        family = await repo.myFamily();
        if (family != null) {
          final results = await Future.wait([
            repo.categories(family!.id),
            repo.memberNames(family!.id),
          ]);
          categories = results[0] as List<Category>;
          memberNames = results[1] as Map<String, String>;
        }
      }
    } catch (e) {
      debugPrint('Gagal memuat sesi: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => db.auth.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

/// Memberi akses AppSession ke seluruh widget.
class SessionScope extends InheritedNotifier<AppSession> {
  const SessionScope({super.key, required AppSession session, required super.child})
      : super(notifier: session);

  static AppSession of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
