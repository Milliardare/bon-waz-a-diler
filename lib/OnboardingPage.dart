import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'marketplacePage.dart';
import 'loginPage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'profilePage.dart';

class OnboardingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade600, Colors.green.shade400],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(30.0),
                      child: Image.asset(
                        "assets/images/bonwaz.png",
                        fit: BoxFit.contain,
                        height: 290,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(35),
                    topRight: Radius.circular(35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    )
                  ],
                ),
                padding: const EdgeInsets.all(28),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Text(
                        "Bon Waz a Diler",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Achetez & vendez facilement\nprès de chez vous",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 35),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 3,
                          ),
                          onPressed: () async {
                              final user = FirebaseAuth.instance.currentUser;

                                    if (user != null) {
                                      final doc = await FirebaseFirestore.instance
                                          .collection('utilisateurs')
                                          .doc(user.uid)
                                          .get();

                                      if (doc.exists && (doc.data()?['profilComplet'] == true)) {
                                        // 🔹 Profil déjà complété → Marketplace
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (_) => MarketplacePage()),
                                        );
                                      } else {
                                        // 🔹 Profil pas complété → Page Profil
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(builder: (_) => ProfilePage()),
                                        );
                                      }
                                    } else {
                                      // 🔹 Pas connecté → Page Login
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(builder: (_) => LoginPage()),
                                      );
                                    }
                            // // 🔹 Vérifie si déjà connecté
                            // final user = FirebaseAuth.instance.currentUser;
                            // if (user != null) {
                            //   Navigator.pushReplacement(
                            //     context,
                            //     MaterialPageRoute(
                            //         builder: (_) => MarketplacePage()),
                            //   );
                            // } else {
                            //   Navigator.pushReplacement(
                            //     context,
                            //     MaterialPageRoute(
                            //         builder: (_) => LoginPage()),
                            //   );
                            // }
                          },
                          child: const Text(
                            "Commencer",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'loginPage.dart';

// class OnboardingPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Column(
//           children: [
//             /// --- Illustration principale ---
//             Expanded(
//               flex: 3,
//               child: Stack(
//                 children: [
//                   /// Dégradé décoratif
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [Colors.green.shade600, Colors.green.shade400],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                     ),
//                   ),

//                   /// Logo centré
//                   Center(
//                     child: Padding(
//                       padding: const EdgeInsets.all(30.0),
//                       child: Image.asset(
//                         "assets/images/bonwaz.png",
//                         fit: BoxFit.contain,
//                         height:290,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             /// --- Texte & bouton ---
//             Expanded(
//               flex: 2,
//               child: Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(35),
//                     topRight: Radius.circular(35),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, -3),
//                     )
//                   ],
//                 ),
//                 padding: const EdgeInsets.all(28),

//                 /// Scroll possible si l'espace est insuffisant
//                 child: SingleChildScrollView(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       /// Nom application
//                       Text(
//                         "Bon Waz a Diler",
//                         style: TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.green.shade700,
//                         ),
//                       ),
//                       const SizedBox(height: 12),

//                       /// Slogan
//                       Text(
//                         "Achetez & vendez facilement\nprès de chez vous",
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: 16,
//                           height: 1.4,
//                           color: Colors.grey.shade700,
//                         ),
//                       ),

//                       const SizedBox(height: 35),

//                       /// Bouton principal
//                       SizedBox(
//                         width: double.infinity,
//                         child: ElevatedButton(
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.green.shade700,
//                             padding: const EdgeInsets.symmetric(vertical: 15),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(30),
//                             ),
//                             elevation: 3,
//                           ),
//                           onPressed: () {
//                             Navigator.pushReplacement(
//                               context,
//                               MaterialPageRoute(builder: (_) => LoginPage()),
//                             );
//                           },
//                           child: const Text(
//                             "Commencer",
//                             style: TextStyle(fontSize: 18, color: Colors.white),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'loginPage.dart';

// class OnboardingPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Column(
//           children: [
//             /// --- Illustration principale ---
//             Expanded(
//               flex: 3,
//               child: Stack(
//                 children: [
//                   /// Dégradé décoratif
//                   Container(
//                     decoration: BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [Colors.green.shade600, Colors.green.shade400],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                     ),
//                   ),

//                   /// Logo
//                   Center(
//                     child: Padding(
//                       padding: const EdgeInsets.all(30.0),
//                       child: Image.asset(
//                         "assets/images/bonwaz.png",
//                         fit: BoxFit.contain,
//                         height: 180,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             /// --- Texte & bouton ---
//             Expanded(
//               flex: 2,
//               child: Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(35),
//                     topRight: Radius.circular(35),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, -3),
//                     )
//                   ],
//                 ),
//                 padding: const EdgeInsets.all(28),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     /// Nom application
//                     Text(
//                       "Bon Waz a Diler",
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.green.shade700,
//                       ),
//                     ),
//                     const SizedBox(height: 12),

//                     /// Slogan
//                     Text(
//                       "Achetez & vendez facilement\nprès de chez vous",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 16,
//                         height: 1.4,
//                         color: Colors.grey.shade700,
//                       ),
//                     ),

//                     const SizedBox(height: 35),

//                     /// Bouton principal
//                     SizedBox(
//                       width: double.infinity,
//                       child: ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green.shade700,
//                           padding: const EdgeInsets.symmetric(vertical: 15),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(30),
//                           ),
//                           elevation: 3,
//                         ),
//                         onPressed: () {
//                           Navigator.pushReplacement(
//                             context,
//                             MaterialPageRoute(builder: (_) => LoginPage()),
//                           );
//                         },
//                         child: const Text(
//                           "Commencer",
//                           style: TextStyle(fontSize: 18, color: Colors.white),
//                         ),
//                       ),
//                     ),

//                     const SizedBox(height: 15),

//                     /// Lien secondaire
//                     TextButton(
//                       onPressed: () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => LoginPage()),
//                         );
//                       },
//                       child: Text(
//                         "J'ai déjà un compte",
//                         style: TextStyle(
//                           fontSize: 15,
//                           color: Colors.green.shade700,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'loginPage.dart';

// class OnboardingPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.green.shade50,
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Image ou illustration
//             Expanded(
//               flex: 3,
//               child: Padding(
//                 padding: const EdgeInsets.all(20.0),
//                 child: Image.asset(
//                   "assets/images/bonwaz.png", // Mets ton image ici
//                   fit: BoxFit.contain,
//                 ),
//               ),
//             ),

//             // Texte de bienvenue
//             Expanded(
//               flex: 2,
//               child: Container(
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(40),
//                     topRight: Radius.circular(40),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, -5),
//                     )
//                   ],
//                 ),
//                 padding: const EdgeInsets.all(24),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       "Bon Waz a Diler",
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.green.shade800,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       "Votre marketplace local pour acheter et vendre facilement.",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: Colors.grey.shade700,
//                       ),
//                     ),
//                     const SizedBox(height: 30),

//                     // Bouton continuer
//                     ElevatedButton(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green.shade700,
//                         padding: const EdgeInsets.symmetric(
//                           vertical: 14,
//                           horizontal: 50,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                         elevation: 4,
//                       ),
//                       onPressed: () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => LoginPage()),
//                         );
//                       },
//                       child: const Text(
//                         "Continuer",
//                         style: TextStyle(fontSize: 18, color: Colors.white),
//                       ),
//                     )
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
