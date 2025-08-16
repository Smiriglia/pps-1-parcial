import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'login.dart';
import 'register.dart';
import 'home_page.dart';
import 'splash_screen.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cosas_lindas_page.dart';
import 'cosas_feas_page.dart';
import 'ver_fotos_lindas_page.dart';
import 'ver_fotos_feas_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginPage(),
        '/register': (context) => RegisterPage(),
        '/home': (context) => HomePage(),
        '/cosasLindas': (context) => CosasLindasPage(),
        '/cosasFeas': (context) => CosasFeasPage(),
        '/verFotosLindas': (context) => VerFotosLindasPage(),
        '/verFotosFeas': (context) => VerFotosFeasPage(),
        '/auth': (context) => StreamBuilder<User?>(
              stream: FirebaseAuth.instance.authStateChanges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.active) {
                  return snapshot.hasData ? HomePage() : RegisterPage();
                }
                return CircularProgressIndicator();
              },
            ),
      },
    );
  }
}
