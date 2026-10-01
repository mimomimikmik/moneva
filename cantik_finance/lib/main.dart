import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // ⬅️ BARU
import 'package:intl/date_symbol_data_local.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';
import 'screens/home_screen.dart';
import 'screens/add_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/bottom_nav.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await DatabaseService.init();
  runApp(const KeuanganCantikApp());
}

class KeuanganCantikApp extends StatelessWidget {
  const KeuanganCantikApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Keuangan Cantik',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),

      // ═══════════════════════════════════════════════════════
      // 🌐 LOCALIZATION — WAJIB untuk showDatePicker Indonesia
      // ═══════════════════════════════════════════════════════
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate, // ⬅️ BARU
        GlobalWidgetsLocalizations.delegate, // ⬅️ BARU
        GlobalCupertinoLocalizations.delegate, // ⬅️ BARU
      ],
      supportedLocales: const [
        Locale('id', 'ID'), // ⬅️ BARU
        Locale('en', 'US'), // ⬅️ BARU
      ],
      locale: const Locale('id', 'ID'), // ⬅️ BARU (default Indonesia)

      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  int _refreshKey = 0;

  void _refreshAll() {
    setState(() {
      _refreshKey++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(key: ValueKey('home_$_refreshKey')),
      AddScreen(
        key: ValueKey('add_$_refreshKey'),
        onSaved: () {
          _refreshAll();
          setState(() => _currentIndex = 0);
        },
      ),
      StatsScreen(key: ValueKey('stats_$_refreshKey')),
      ProfileScreen(key: ValueKey('profile_$_refreshKey')),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
