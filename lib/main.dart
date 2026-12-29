import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_root.dart';
import 'core/app_constants.dart';
import 'state/app_state_controller.dart';
import 'theme/app_colors.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const UniwayApp());
}

class UniwayApp extends StatefulWidget {
  final AppStateController? controller;
  const UniwayApp({super.key, this.controller});

  @override
  State<UniwayApp> createState() => _UniwayAppState();
}

class _UniwayAppState extends State<UniwayApp> {
  late final AppStateController _state;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _state = widget.controller ?? AppStateController();
    _state.addListener(_onStateChanged);
    _state.loadPreferences();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    if (_ownsController) {
      _state.dispose();
    }
    super.dispose();
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final cardColor =
        isDark ? const Color(0xFF1B2935) : const Color(0xFFFFFFFF);
    final bgColor =
        isDark ? const Color(0xFF101820) : const Color(0xFFF4F7FA);
    final textColor =
        isDark ? const Color(0xFFE7EEF5) : const Color(0xFF0D1B2A);
    final subColor =
        isDark ? const Color(0xFFB7C7D6) : const Color(0xFF4A6278);
    final borderColor =
        isDark ? const Color(0xFF344554) : const Color(0xFFDDE3EC);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: brightness,
    ).copyWith(
      primary: AppColors.blue,
      onPrimary: Colors.white,
      surface: cardColor,
      onSurface: textColor,
      onSurfaceVariant: subColor,
      outline: borderColor,
    );
    final baseTextTheme =
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: GoogleFonts.cairo().fontFamily,
      scaffoldBackgroundColor: bgColor,
      colorScheme: colorScheme,
      textTheme: GoogleFonts.cairoTextTheme(baseTextTheme),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${AppConstants.appName} - ${AppConstants.appSubtitle}',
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
      themeMode: _state.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        );
      },
      home: AppRoot(
        state: _state,
        notificationsEnabled: _state.notificationsEnabled,
        darkModeEnabled: _state.darkModeEnabled,
        onNotificationsChanged: _state.setNotificationsEnabled,
        onDarkModeChanged: _state.setDarkModeEnabled,
      ),
    );
  }
}
