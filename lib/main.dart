import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/start/start_screen.dart';
import 'screens/client/client_home_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> _openBusinessFromCode(String code) async {
  final cleanCode = code.trim().toUpperCase();
  if (cleanCode.isEmpty) return;

  final snapshot = await FirebaseFirestore.instance
      .collection('owners')
      .where('businessCode', isEqualTo: cleanCode)
      .limit(1)
      .get();

  if (snapshot.docs.isEmpty) return;

  final ownerId = snapshot.docs.first.id;

  navigatorKey.currentState?.pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (_) => ClientHomeScreen(ownerId: ownerId),
    ),
    (route) => false,
  );
}

Future<void> _handleIncomingUri(Uri uri) async {
  if (uri.scheme != 'lookapppro') return;

  if (uri.host == 'business') {
    final codeFromPath =
        uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
    await _openBusinessFromCode(codeFromPath);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final appLinks = AppLinks();

  final initialUri = await appLinks.getInitialLink();
  runApp(const MyApp());

  if (initialUri != null) {
    scheduleMicrotask(() async {
      await _handleIncomingUri(initialUri);
    });
  }

  appLinks.uriLinkStream.listen((uri) async {
    await _handleIncomingUri(uri);
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      title: 'LookApp Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const StartScreen(),
    );
  }
}
