import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models.dart';
import '../features/account/account_page.dart';
import '../features/auth/login_page.dart';
import '../features/family/family_setup_page.dart';
import '../features/home/home_page.dart';
import '../features/reports/reports_page.dart';
import '../features/transactions/transaction_form_page.dart';
import '../features/transactions/transactions_page.dart';
import 'session.dart';
import 'theme.dart';

class DommiApp extends StatefulWidget {
  const DommiApp({super.key, required this.client});

  final SupabaseClient client;

  @override
  State<DommiApp> createState() => _DommiAppState();
}

class _DommiAppState extends State<DommiApp> {
  late final AppSession session = AppSession(widget.client);
  late final GoRouter router = _buildRouter(session);

  @override
  void dispose() {
    session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SessionScope(
      session: session,
      child: MaterialApp.router(
        title: 'Dommi',
        debugShowCheckedModeBanner: false,
        theme: DommiTheme.light(),
        routerConfig: router,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
      ),
    );
  }
}

const _openRoutes = {'/splash', '/login', '/keluarga'};

GoRouter _buildRouter(AppSession s) => GoRouter(
      initialLocation: '/splash',
      refreshListenable: s,
      redirect: (context, state) {
        final loc = state.matchedLocation;
        if (s.loading) return loc == '/splash' ? null : '/splash';
        if (s.user == null) return loc == '/login' ? null : '/login';
        if (s.family == null) return loc == '/keluarga' ? null : '/keluarga';
        if (_openRoutes.contains(loc)) return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const _Splash()),
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        GoRoute(path: '/keluarga', builder: (_, _) => const FamilySetupPage()),
        GoRoute(
          path: '/tambah',
          builder: (_, state) =>
              TransactionFormPage(existing: state.extra as Txn?),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => _TabShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/', builder: (_, _) => const HomePage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                  path: '/transaksi',
                  builder: (_, _) => const TransactionsPage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/laporan', builder: (_, _) => const ReportsPage()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/akun', builder: (_, _) => const AccountPage()),
            ]),
          ],
        ),
      ],
    );

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _TabShell extends StatelessWidget {
  const _TabShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      floatingActionButton: shell.currentIndex <= 1
          ? FloatingActionButton(
              tooltip: 'Tambah transaksi',
              backgroundColor: DommiColors.primary,
              foregroundColor: Colors.white,
              shape: const CircleBorder(),
              onPressed: () => context.push('/tambah'),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}
