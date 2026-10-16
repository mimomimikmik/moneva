import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'theme/app_theme.dart';
import 'services/database_service.dart';
import 'services/theme_service.dart';
import 'screens/home_screen.dart';
import 'screens/add_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/layout_screen.dart';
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
    return ValueListenableBuilder(
      valueListenable: DatabaseService.settings.listenable(),
      builder: (context, _, __) {
        final themeMode = ThemeService.getCurrentTheme().themeMode;
        return MaterialApp(
          title: 'Keuangan Cantik',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          darkTheme: buildAppDarkTheme(),
          themeMode: themeMode,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('id', 'ID'),
            Locale('en', 'US'),
          ],
          locale: const Locale('id', 'ID'),
          home: const MainNavigation(),
        );
      },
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
      LayoutScreen(key: ValueKey('layout_$_refreshKey')),
      ProfileScreen(key: ValueKey('profile_$_refreshKey')),
    ];

    final safeIndex = _currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: safeIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
