import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/dark_theme.dart';
import '../core/theme/light_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import 'app_config.dart';
import 'routes.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class BookStoreApp extends StatefulWidget {
  const BookStoreApp({super.key});

  @override
  State<BookStoreApp> createState() => _BookStoreAppState();
}

class _BookStoreAppState extends State<BookStoreApp> {
  @override
  void initState() {
    super.initState();
    // If the token expires while using the app, send the user back to login.
    context.read<AuthProvider>().onSessionExpired = () {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(Routes.login, (r) => false);
    };
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().mode;
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      theme: LightTheme.theme,
      darkTheme: DarkTheme.theme,
      themeMode: themeMode,
      initialRoute: Routes.splash,
      onGenerateRoute: Routes.generate,
    );
  }
}
