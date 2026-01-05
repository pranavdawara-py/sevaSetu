import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login/login_screen.dart';
import 'ngoinfo/ngolistscreen.dart';
import 'ngo_dashboard/ngo_dashboard_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final String? loggedInUserType = prefs.getString('userType');
  final String? loggedInUserId = prefs.getString('userId');
  final String? loggedInUserName = prefs.getString('userName');

  Widget initialScreen;
  if (loggedInUserType != null && loggedInUserId != null && loggedInUserName != null) {
    if (loggedInUserType == 'ngo') {
      initialScreen = NgoDashboardScreen(ngoId: loggedInUserId, ngoName: loggedInUserName);
    } else {
      initialScreen = NgoListScreen(
        userName: loggedInUserName, 
        userId: loggedInUserId, 
        userType: loggedInUserType
      );
    }
  } else {
    // Start with NGO List Screen as Guest if not logged in
    initialScreen = const NgoListScreen(userName: "Guest", userId: null, userType: "Viewer");
  }

  runApp(SevaSetuApp(initialScreen: initialScreen));
}

class SevaSetuApp extends StatelessWidget {
  final Widget initialScreen;
  const SevaSetuApp({super.key, required this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SevaSetu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      home: initialScreen,
      routes: {
        '/login': (context) => const LoginScreen(),
        '/ngo_list': (context) => const NgoListScreen(userName: "Guest", userId: null, userType: "Viewer"),
      },
    );
  }
}
