import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nav_bars/config.dart';
import 'package:nav_bars/demo/demo_frame.dart';
import 'package:nav_bars/demo/demo_service.dart';
//language and theme
import 'package:nav_bars/l10n/app_localizations.dart';
import 'package:nav_bars/style/app_theme.dart';
//screens
import 'package:nav_bars/screens/routes.dart';
import 'package:nav_bars/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (AppConfig.isDemo) {
    await DemoService.instance.load();
  } else {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  final loggedIn = SupabaseService().currentUser != null;
  final String initialRoute = loggedIn ? AppRoutes.home : AppRoutes.login;

  runApp(MainApp(initialRoute: initialRoute));
}

class MainApp extends StatefulWidget {
  final String initialRoute;
  const MainApp({super.key, required this.initialRoute});

  static void setLocale(BuildContext context, Locale newLocale) {
    var state = context.findAncestorStateOfType<_MainAppState>();
    state?.setLocale(newLocale);
  }

  static void setThemeMode(BuildContext context, ThemeMode themeMode) {
    var state = context.findAncestorStateOfType<_MainAppState>();
    state?.setThemeMode(themeMode);
  }

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  Locale? _locale;
  ThemeMode _themeMode = AppConfig.isDemo ? ThemeMode.dark : ThemeMode.system;
  final _navigatorKey = GlobalKey<NavigatorState>();

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  void setThemeMode(ThemeMode themeMode) {
    setState(() {
      _themeMode = themeMode;
    });
  }

  Widget _buildDemoFrame(BuildContext context, Widget? child) => DemoFrame(
        onReset: () => _navigatorKey.currentState
            ?.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false),
        child: child!,
      );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Deep Space',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      builder: AppConfig.isDemo ? _buildDemoFrame : null,
      locale: _locale,
      themeMode: _themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      initialRoute: widget.initialRoute,
      routes: AppRoutes.routes,
    );
  }
}
