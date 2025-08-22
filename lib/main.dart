

// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:nom_du_projet/OnboardingPage.dart';
// import 'package:intl/date_symbol_data_local.dart'; // <<< à ajouter
// import 'firebase_options.dart'; // généré par flutterfire configure

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // 🔹 Initialisation Firebase AVANT de lancer l'app
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   runApp(BonWazADilerApp());
// }

// class BonWazADilerApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: "Bon Waz a Diler",
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//       ),
//       home: OnboardingPage(),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:nom_du_projet/OnboardingPage.dart';
// import 'firebase_options.dart'; // généré par flutterfire configure

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // 🔹 Initialisation Firebase AVANT de lancer l'app
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
  

//   runApp(BonWazADilerApp());
// }

// class BonWazADilerApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: "Bon Waz a Diler",
//       theme: ThemeData(
//         primarySwatch: Colors.green,
//       ),
//       home: OnboardingPage(),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nom_du_projet/OnboardingPage.dart';
import 'firebase_options.dart'; // généré par flutterfire configure
import 'package:intl/date_symbol_data_local.dart'; // ← ajouter ceci

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 Initialisation Firebase AVANT de lancer l'app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 🔹 Initialisation des données locales pour intl (français)
  await initializeDateFormatting('fr_FR', null);

  runApp(const BonWazADilerApp());
}

class BonWazADilerApp extends StatelessWidget {
  const BonWazADilerApp({super.key}); // ← ajouter super.key

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Bon Waz a Diler",
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: OnboardingPage(),
    );
  }
}


