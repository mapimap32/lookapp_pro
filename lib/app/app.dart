import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../screens/auth/owner_login_screen.dart';

class LookApp extends StatelessWidget {
  const LookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LookApp Pro',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData) {
            return const DashboardScreen();
          }

          return const OwnerLoginScreen();
        },
      ),
    );
  }
}
