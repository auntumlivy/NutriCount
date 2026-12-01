import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/admin_shell.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'services/data_service.dart';
import 'services/firestore_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  DataService.instance = FirestoreService();
  runApp(const NutriCountApp());
}

class NutriCountApp extends StatelessWidget {
  const NutriCountApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NutriCount',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        final user = snap.data;
        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, roleSnap) {
            if (roleSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            if (roleSnap.hasError) {
              return Scaffold(
                body: Center(child: Text('Error Firestore: ${roleSnap.error}')),
              );
            }
            final data = roleSnap.data?.data() as Map<String, dynamic>?;
            final role = data?['role']?.toString().trim();
            debugPrint('DEBUG UID: ${user.uid} | DATA: $data | ROLE: $role');

            if (role == 'admin') {
              return const AdminShell();
            }
            return const MainShell();
          },
        );
      },
    );
  }
}