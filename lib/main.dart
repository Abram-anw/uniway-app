import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_root.dart';
import 'theme/app_colors.dart';

void main() {
  runApp(const UniwayApp());
}

class UniwayApp extends StatefulWidget {
  const UniwayApp({super.key});

  @override
  State<UniwayApp> createState() => _UniwayAppState();
}

class _UniwayAppState extends State<UniwayApp> {
  static const _notificationsEnabledKey = 'uniway_notifications_enabled';
  static const _darkModeEnabledKey = 'uniway_dark_mode_enabled';

  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadAppSettings();
  }

  Future<void> _loadAppSettings() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    final darkModeEnabled = preferences.getBool(_darkModeEnabledKey) ?? false;
    AppColors.isDarkMode = darkModeEnabled;
    setState(() {
      _notificationsEnabled =
          preferences.getBool(_notificationsEnabledKey) ?? true;
      _darkModeEnabled = darkModeEnabled;
    });
  }

  Future<void> _setNotificationsEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_notificationsEnabledKey, enabled);
    if (!mounted) return;
    setState(() => _notificationsEnabled = enabled);
  }

  Future<void> _setDarkModeEnabled(bool enabled) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeEnabledKey, enabled);
    if (!mounted) return;
    AppColors.isDarkMode = enabled;
    setState(() => _darkModeEnabled = enabled);
  }

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.blue,
      onPrimary: Colors.white,
      surface: AppColors.card,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textSub,
      outline: AppColors.border,
    );
    final baseTextTheme = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: GoogleFonts.cairo().fontFamily,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: colorScheme,
      textTheme: GoogleFonts.cairoTextTheme(baseTextTheme),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UNIWAY - دليل الخدمات الجامعية الذكي',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: _darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        );
      },
      home: AppRoot(
        notificationsEnabled: _notificationsEnabled,
        darkModeEnabled: _darkModeEnabled,
        onNotificationsChanged: _setNotificationsEnabled,
        onDarkModeChanged: _setDarkModeEnabled,
      ),
    );
  }
}
