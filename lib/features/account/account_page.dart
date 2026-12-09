import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/session.dart';
import '../../app/theme.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final family = session.family!;
    final me = session.user!;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun & Keluarga')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: DommiColors.soft,
                foregroundColor: DommiColors.primary,
                child: Icon(Icons.person),
              ),
              title: Text(session.nameOf(me.id)),
              subtitle: Text(me.email ?? ''),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(family.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Keluarga Anda'),
                ),
                ListTile(
                  leading: const Icon(Icons.key_outlined),
                  title: const Text('Kode undangan'),
                  subtitle: Text(
                    family.inviteCode,
                    style: const TextStyle(fontSize: 20, letterSpacing: 4, fontWeight: FontWeight.w700, color: DommiColors.primary),
                  ),
                  trailing: IconButton(
                    tooltip: 'Salin kode',
                    icon: const Icon(Icons.copy),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: family.inviteCode));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Kode disalin. Kirim ke pasangan Anda.')),
                        );
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                for (final e in session.memberNames.entries)
                  ListTile(
                    leading: const Icon(Icons.people_outline),
                    title: Text(e.value),
                    subtitle: e.key == me.id ? const Text('Anda') : null,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: DommiColors.expense,
              backgroundColor: Colors.white,
            ),
            onPressed: session.signOut,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
