import 'package:yaps/services/auth/auth_gate.dart';
import 'package:yaps/firebase_options.dart';
import 'package:yaps/themes/dark_mode.dart';
import 'package:yaps/themes/light_mode.dart';
import 'package:yaps/themes/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
      ],
      child: Builder(builder: (BuildContext context) {
        final themeProvider = Provider.of<ThemeProvider>(context);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Yaps',
          home: const AuthGate(),
          themeMode: themeProvider.themeMode,
          theme: lightMode,
          darkTheme: darkMode,
        );
      }),
    );
  }
}
