import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:smarthomex3/providers/theme_provider.dart';
import 'package:smarthomex3/screens/intro_screen.dart';
import 'package:smarthomex3/screens/login_screen.dart';
import 'package:smarthomex3/screens/home_screen.dart';
import 'package:smarthomex3/utils/app_theme.dart';
import 'package:smarthomex3/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const SmartHomeXApp(),
    ),
  );
}

class SmartHomeXApp extends StatelessWidget {
  const SmartHomeXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'SmartHomeX',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: themeProvider.themeMode,
          // **EDITED**: Set the initial route to always be the intro screen
          initialRoute: '/intro',
          routes: {
            '/intro': (context) => const IntroScreen(),
            '/login': (context) => const LoginScreen(),
            '/home': (context) => const HomePage(),
          },
        );
      },
    );
  }
}
