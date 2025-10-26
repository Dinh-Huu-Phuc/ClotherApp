import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e_commerce_app/Views/Role_based_login/Admin/Screen/admin_home_screen.dart';
import 'package:e_commerce_app/Views/Role_based_login/User/Screen/user_app_main_screen.dart';
import 'package:e_commerce_app/Views/Role_based_login/login_screen.dart';
import 'package:e_commerce_app/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProviderScope(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: AuthStateHandler(),
      ),
    );
  }
}

// Now that we have successfully implemented role-based login, we will focus on keeping the user logged in; the user can remain logged in until they log out.
// Until now, Every time we restart the app, we need to log in again.
class AuthStateHandler extends StatefulWidget {
  const AuthStateHandler({super.key});

  @override
  State<AuthStateHandler> createState() => _AuthStateHandlerState();
}

class _AuthStateHandlerState extends State<AuthStateHandler> {
  User? _currentUser;
  String? _userRole;
  @override
  void initState() {
    _initializeAuthState();
    super.initState();
  }

  void _initializeAuthState() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (!mounted) return; // prevent setState if the widget is disposed
      setState(() {
        _currentUser = user;
      });
      if (user != null) {
        final userDoc = await FirebaseFirestore.instance
            .collection(
                "users") // this is the same collection that we have created during signup
            .doc(user.uid)
            .get();
        if (!mounted) return; // prevent setState if the widget is disposed
        if (userDoc.exists) {
          setState(() {
            _userRole = userDoc['role'];
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const LoginScreen();
    }
    if (_userRole == null) {
      // show a loading scaffold
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    // for keep user login
    return _userRole == "Admin"
        ? const AdminHomeScreen()
        : const UserAppMainScreen();
  }
}

// now lets mange a folder structure
// we have complete our e-commerce app
// thanks for watching. 

