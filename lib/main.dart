import 'dart:async';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:sqflite/sqflite.dart'; // For databaseFactory
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'; // For web factory
import 'package:provider/provider.dart';
import 'data/local/app_database.dart';
import 'data/repositories/trip_repository.dart';
import 'data/remote/auth_service.dart';
import 'data/remote/firestore_service.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/home/home_screen.dart';
import 'core/theme.dart';

// A data class to hold the result of the initialization
class AppDependencies {
  final AppDatabase database;
  AppDependencies({required this.database});
}

Future<AppDependencies> _initializeApp() async {
  try {
    await Firebase.initializeApp();
  } catch (e) {
    if (kDebugMode) {
      print('Firebase init warning: $e');
    }
  }

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final database = await $FloorAppDatabase
      .databaseBuilder('app_database.db')
      .build()
      .timeout(const Duration(seconds: 3));

  return AppDependencies(database: database);
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Future<AppDependencies> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeApp();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppDependencies>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Initializing...'),
                  ],
                ),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SingleChildScrollView(
                    child: Text(
                      'Initialization Error:\n${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final dependencies = snapshot.data!;
        return MultiProvider(
          providers: [
            Provider<AuthService>(create: (_) => AuthService()),
            Provider<FirestoreService>(create: (_) => FirestoreService()),
            ProxyProvider<FirestoreService, TripRepository>(
              update: (_, firestoreService, __) =>
                  TripRepository(dependencies.database.tripDao, firestoreService),
            ),
            ChangeNotifierProxyProvider<AuthService, AuthProvider>(
              create: (context) => AuthProvider(context.read<AuthService>()),
              update: (_, authService, prev) =>
              prev ?? AuthProvider(authService),
            ),
          ],
          child: MaterialApp(
            title: 'Gravity Trip Budget',
            theme: AppTheme.lightTheme,
            home: const AuthWrapper(),
          ),
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return StreamBuilder<Object?>( // Listen to user stream
      stream: authProvider.userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          if (snapshot.hasData) {
            return const HomeScreen();
          } else {
            return const LoginScreen();
          }
        } 
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
