import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/session.dart';
import '../../app/theme.dart';

/// Buat keluarga baru atau gabung dengan kode undangan pasangan.
class FamilySetupPage extends StatefulWidget {
  const FamilySetupPage({super.key});

  @override
  State<FamilySetupPage> createState() => _FamilySetupPageState();
}

class _FamilySetupPageState extends State<FamilySetupPage> {
  final _familyName = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _familyName.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final session = SessionScope.of(context);
    setState(() => _busy = true);
    try {
      await action();
      await session.reload(quiet: true);
    } on PostgrestException catch (e) {
      _show(e.message.contains('tidak ditemukan')
          ? 'Kode undangan tidak ditemukan.'
          : 'Gagal: ${e.message}');
    } catch (e) {
      _show('Gagal: $e');
    } finally {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Siapkan Keluarga'),
        actions: [
          TextButton(onPressed: session.signOut, child: const Text('Keluar')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Satu keluarga dipakai berdua. Salah satu membuat keluarga, '
            'lalu pasangan bergabung dengan kode undangan.',
            style: TextStyle(color: DommiColors.muted),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Buat keluarga baru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _familyName,
                    decoration: const InputDecoration(labelText: 'Nama keluarga', hintText: 'Keluarga Arief'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () {
                            final name = _familyName.text.trim();
                            if (name.isEmpty) return _show('Isi nama keluarga');
                            _run(() => session.repo.createFamily(name));
                          },
                    child: const Text('Buat keluarga'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Gabung dengan kode pasangan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 6,
                    decoration: const InputDecoration(labelText: 'Kode undangan (6 huruf)'),
                  ),
                  const SizedBox(height: 4),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: _busy
                        ? null
                        : () {
                            final code = _code.text.trim();
                            if (code.length != 6) return _show('Kode harus 6 karakter');
                            _run(() => session.repo.joinFamily(code));
                          },
                    child: const Text('Gabung'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
