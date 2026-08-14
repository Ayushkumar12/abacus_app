import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'Brain Builders Abacus',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF007AFF),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF007AFF),
            primary: const Color(0xFF007AFF),
            secondary: const Color(0xFFFFCC00),
          ),
          scaffoldBackgroundColor: const Color(0xFFF2F6FC),
          useMaterial3: true,
          fontFamily: 'Inter', // Fits standard default fallback clean rendering
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
