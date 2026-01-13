import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/theme_constants.dart';
import 'providers/app_provider.dart';
import 'screens/navigation_container.dart';
import 'screens/login_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: const What2CookApp(),
    ),
  );
}

class What2CookApp extends StatelessWidget {
  const What2CookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'What2Cook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isAuthenticated) {
            return const NavigationContainer();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}
