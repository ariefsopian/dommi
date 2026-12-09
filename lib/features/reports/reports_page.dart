import 'package:material_ui/material_ui.dart';

import '../../shared/widgets.dart';

/// Laporan mingguan/bulanan dan statistik dibangun di Langkah 3.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: const Center(
        child: EmptyState('Laporan mingguan, bulanan dan statistik akan hadir di langkah berikutnya.'),
      ),
    );
  }
}
