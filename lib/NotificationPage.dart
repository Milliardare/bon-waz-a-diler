import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'ProduitNotifiDetailPage.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialisation de la locale FR
    initializeDateFormatting('fr_FR', null);

    final userId = FirebaseAuth.instance.currentUser?.uid;

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Mes Publications'),
          backgroundColor: Colors.green,
        ),
        body: const Center(child: Text("Vous devez être connecté")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Publications'),
        backgroundColor: Colors.green[700],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('produits')
            .where('vendeurId', isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Aucune publication'));
          }

          final produits = snapshot.data!.docs;
          final screenWidth = MediaQuery.of(context).size.width;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: produits.length,
            itemBuilder: (context, i) {
              final p = produits[i];
              final date = ((p['dateAjout'] as Timestamp?)?.toDate() ?? DateTime.now()).toLocal();
              final formattedDate = DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

              // final date =
              //     (p['dateAjout'] as Timestamp?)?.toDate() ?? DateTime.now();
              // final formattedDate =
              //     DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProduitNotifiDetailPage(
                        produit: p.data() as Map<String, dynamic>,
                      ),
                    ),
                  );
                },
                child: Card(
                  elevation: 4,
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image responsive
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: (p['imagesUrls'] != null &&
                                  (p['imagesUrls'] as List).isNotEmpty)
                              ? Image.network(
                                  p['imagesUrls'][0],
                                  width: screenWidth * 0.25,
                                  height: screenWidth * 0.25,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: screenWidth * 0.25,
                                  height: screenWidth * 0.25,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.image,
                                      color: Colors.grey, size: 40),
                                ),
                        ),
                        const SizedBox(width: 12),
                        // Infos produit
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p['nom'] ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p['categorie'] ?? '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${p['prix'] ?? 0} FCFA',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Colors.green,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      formattedDate,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600]),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart';
// import 'ProduitNotifiDetailPage.dart'; // ← Assure-toi que ce fichier existe et est importé

// class NotificationPage extends StatelessWidget {
//   const NotificationPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // Initialisation de la locale FR
//     initializeDateFormatting('fr_FR', null);

//     final userId = FirebaseAuth.instance.currentUser?.uid;

//     if (userId == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Mes Publications'),
//           backgroundColor: Colors.green,
//         ),
//         body: const Center(child: Text("Vous devez être connecté")),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mes Publications'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('produits')
//             .where('vendeurId', isEqualTo: userId)
//             // .orderBy('dateAjout', descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text('Aucune publication'));
//           }

//           final produits = snapshot.data!.docs;

//           return ListView.builder(
//             padding: const EdgeInsets.all(12),
//             itemCount: produits.length,
//             itemBuilder: (context, i) {
//               final p = produits[i];
//               final date =
//                   (p['dateAjout'] as Timestamp?)?.toDate() ?? DateTime.now();
//               final formattedDate =
//                   DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

//               return GestureDetector(
//                 onTap: () {
//                   // Ici on ouvre la page de détail du produit
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => ProduitNotifiDetailPage(
//                         produit: p.data() as Map<String, dynamic>,
//                       ),
//                     ),
//                   );
//                 },
//                 child: Card(
//                   elevation: 4,
//                   margin: const EdgeInsets.symmetric(vertical: 6),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16)),
//                   color: Colors.green[50],
//                   child: Padding(
//                     padding: const EdgeInsets.all(12),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Image du produit
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(12),
//                           child: (p['imagesUrls'] != null &&
//                                   (p['imagesUrls'] as List).isNotEmpty)
//                               ? Image.network(
//                                   p['imagesUrls'][0],
//                                   width: 80,
//                                   height: 80,
//                                   fit: BoxFit.cover,
//                                 )
//                               : Container(
//                                   width: 80,
//                                   height: 80,
//                                   color: Colors.grey[300],
//                                   child: const Icon(Icons.image,
//                                       color: Colors.grey, size: 40),
//                                 ),
//                         ),
//                         const SizedBox(width: 12),
//                         // Infos produit
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 p['nom'] ?? '',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 17,
//                                   color: Colors.black87,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 p['categorie'] ?? '',
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: Colors.grey[700],
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     '${p['prix'] ?? 0} FCFA',
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 15,
//                                       color: Colors.green,
//                                     ),
//                                   ),
//                                   Text(
//                                     formattedDate,
//                                     style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey[600]),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart';

// class NotificationPage extends StatelessWidget {
//   const NotificationPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // Initialisation de la locale FR
//     initializeDateFormatting('fr_FR', null);

//     final userId = FirebaseAuth.instance.currentUser?.uid;

//     if (userId == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Mes Publications'),
//           backgroundColor: Colors.green,
//         ),
//         body: const Center(child: Text("Vous devez être connecté")),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mes Publications'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('produits')
//             .where('vendeurId', isEqualTo: userId)
//             .orderBy('dateAjout', descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text('Aucune publication'));
//           }

//           final produits = snapshot.data!.docs;

//           return ListView.builder(
//             padding: const EdgeInsets.all(12),
//             itemCount: produits.length,
//             itemBuilder: (context, i) {
//               final p = produits[i];
//               final date = (p['dateAjout'] as Timestamp?)?.toDate() ?? DateTime.now();
//               final formattedDate =
//                   DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

//               return GestureDetector(
//                 onTap: () {
//                   // Optionnel : naviguer vers une page détail produit
//                 },
//                 child: Card(
//                   elevation: 4,
//                   margin: const EdgeInsets.symmetric(vertical: 6),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16)),
//                   color: Colors.green[50],
//                   child: Padding(
//                     padding: const EdgeInsets.all(12),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Image du produit
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(12),
//                           child: (p['imagesUrls'] != null &&
//                                   (p['imagesUrls'] as List).isNotEmpty)
//                               ? Image.network(
//                                   p['imagesUrls'][0],
//                                   width: 80,
//                                   height: 80,
//                                   fit: BoxFit.cover,
//                                 )
//                               : Container(
//                                   width: 80,
//                                   height: 80,
//                                   color: Colors.grey[300],
//                                   child: const Icon(Icons.image,
//                                       color: Colors.grey, size: 40),
//                                 ),
//                         ),
//                         const SizedBox(width: 12),
//                         // Infos produit
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 p['nom'] ?? '',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 17,
//                                   color: Colors.black87,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 p['categorie'] ?? '',
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: Colors.grey[700],
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     '${p['prix'] ?? 0} FCFA',
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 15,
//                                       color: Colors.green,
//                                     ),
//                                   ),
//                                   Text(
//                                     formattedDate,
//                                     style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey[600]),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart'; // ← important pour fr_FR

// class NotificationPage extends StatelessWidget {
//   const NotificationPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // On initialise la locale ici (au cas où main.dart ne le ferait pas)
//     initializeDateFormatting('fr_FR', null);

//     // Liste fictive de produits / notifications
//     final List<Map<String, dynamic>> fakeProduits = [
//       {
//         'nom': 'Produit 1',
//         'categorie': 'Électronique',
//         'prix': 1200,
//         'imagesUrls': [],
//         'dateAjout': DateTime.now(),
//       },
//       {
//         'nom': 'Produit 2',
//         'categorie': 'Mode',
//         'prix': 4500,
//         'imagesUrls': [],
//         'dateAjout': DateTime.now().subtract(const Duration(days: 1)),
//       },
//       {
//         'nom': 'Produit 3',
//         'categorie': 'Maison & Décoration',
//         'prix': 7800,
//         'imagesUrls': [],
//         'dateAjout': DateTime.now().subtract(const Duration(days: 2)),
//       },
//     ];

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mes Publications'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: ListView.builder(
//         padding: const EdgeInsets.all(12),
//         itemCount: fakeProduits.length,
//         itemBuilder: (context, i) {
//           final p = fakeProduits[i];
//           final DateTime date = p['dateAjout'];
//           final String formattedDate =
//               DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

//           return GestureDetector(
//             onTap: () {
//               // Naviguer vers détail produit si souhaité
//             },
//             child: Card(
//               elevation: 4,
//               margin: const EdgeInsets.symmetric(vertical: 6),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16)),
//               color: Colors.green[50],
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Image du produit
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: p['imagesUrls'] != null &&
//                               p['imagesUrls'].isNotEmpty
//                           ? Image.network(
//                               p['imagesUrls'][0],
//                               width: 80,
//                               height: 80,
//                               fit: BoxFit.cover,
//                             )
//                           : Container(
//                               width: 80,
//                               height: 80,
//                               color: Colors.grey[300],
//                               child: const Icon(Icons.image,
//                                   color: Colors.grey, size: 40),
//                             ),
//                     ),
//                     const SizedBox(width: 12),
//                     // Infos produit
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             p['nom'] ?? '',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 17,
//                               color: Colors.black87,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             p['categorie'] ?? '',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.grey[700],
//                             ),
//                           ),
//                           const SizedBox(height: 8),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 '${p['prix'] ?? 0} FCFA',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 15,
//                                   color: Colors.green,
//                                 ),
//                               ),
//                               Text(
//                                 formattedDate,
//                                 style: TextStyle(
//                                     fontSize: 12, color: Colors.grey[600]),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }




// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart';

// class NotificationPage extends StatelessWidget {
//   const NotificationPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final String? uid = FirebaseAuth.instance.currentUser?.uid;

//     if (uid == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: const Text('Mes Publications'),
//           backgroundColor: Colors.green[700],
//         ),
//         body: const Center(
//           child: Text(
//             'Connectez-vous pour voir vos publications',
//             style: TextStyle(fontSize: 18),
//           ),
//         ),
//       );
//     }

//     // Référence aux produits de l'utilisateur
//     final produitsRef = FirebaseFirestore.instance
//         .collection('produits')
//         .where('vendeurId', isEqualTo: uid)
//         .orderBy('dateAjout', descending: true);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Mes Publications'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: produitsRef.snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.hasError) {
//             return Center(child: Text('Erreur: ${snapshot.error}'));
//           }
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final docs = snapshot.data!.docs;
//           if (docs.isEmpty) {
//             return const Center(
//               child: Text(
//                 'Aucune publication',
//                 style: TextStyle(fontSize: 18),
//               ),
//             );
//           }

//           return ListView.builder(
//             padding: const EdgeInsets.all(12),
//             itemCount: docs.length,
//             itemBuilder: (context, i) {
//               final p = docs[i].data() as Map<String, dynamic>;
//               final Timestamp? ts = p['dateAjout'];
//               final DateTime date = ts?.toDate() ?? DateTime.now();
//               final String formattedDate =
//                   DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

//               return GestureDetector(
//                 onTap: () {
//                   // Naviguer vers détail produit si souhaité
//                 },
//                 child: Card(
//                   elevation: 4,
//                   margin: const EdgeInsets.symmetric(vertical: 6),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16)),
//                   color: Colors.green[50],
//                   child: Padding(
//                     padding: const EdgeInsets.all(12),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Image du produit
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(12),
//                           child: p['imagesUrls'] != null &&
//                                   p['imagesUrls'].isNotEmpty
//                               ? Image.network(
//                                   p['imagesUrls'][0],
//                                   width: 80,
//                                   height: 80,
//                                   fit: BoxFit.cover,
//                                 )
//                               : Container(
//                                   width: 80,
//                                   height: 80,
//                                   color: Colors.grey[300],
//                                   child: const Icon(Icons.image,
//                                       color: Colors.grey, size: 40),
//                                 ),
//                         ),
//                         const SizedBox(width: 12),
//                         // Infos produit
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 p['nom'] ?? '',
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 17,
//                                   color: Colors.black87,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 p['categorie'] ?? '',
//                                 style: TextStyle(
//                                   fontSize: 14,
//                                   color: Colors.grey[700],
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Text(
//                                     '${p['prix'] ?? 0} FCFA',
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 15,
//                                       color: Colors.green,
//                                     ),
//                                   ),
//                                   Text(
//                                     formattedDate,
//                                     style: TextStyle(
//                                         fontSize: 12,
//                                         color: Colors.grey[600]),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:intl/intl.dart';

// class NotificationsPage extends StatelessWidget {
//   const NotificationsPage({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final String? uid = FirebaseAuth.instance.currentUser?.uid;

//     if (uid == null) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Notifications')),
//         body: const Center(
//           child: Text(
//             'Connectez-vous pour voir vos notifications',
//             style: TextStyle(fontSize: 18),
//           ),
//         ),
//       );
//     }

//     final notificationsRef = FirebaseFirestore.instance
//         .collection('notifications')
//         .where('userId', isEqualTo: uid)
//         .orderBy('date', descending: true);

//     return Scaffold(
//       appBar: AppBar(title: const Text('Notifications')),
//       body: RefreshIndicator(
//         onRefresh: () async {
//           // Ici on peut forcer la mise à jour si besoin
//         },
//         child: StreamBuilder<QuerySnapshot>(
//           stream: notificationsRef.snapshots(),
//           builder: (context, snapshot) {
//             if (snapshot.hasError) {
//               return Center(child: Text('Erreur: ${snapshot.error}'));
//             }
//             if (!snapshot.hasData) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             final docs = snapshot.data!.docs;
//             if (docs.isEmpty) {
//               return const Center(
//                 child: Text(
//                   'Aucune notification',
//                   style: TextStyle(fontSize: 18),
//                 ),
//               );
//             }

//             return ListView.separated(
//               padding: const EdgeInsets.all(12),
//               itemCount: docs.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 10),
//               itemBuilder: (context, i) {
//                 final n = docs[i].data() as Map<String, dynamic>;
//                 final bool isRead = n['lu'] == true;
//                 final Timestamp? ts = n['date'];
//                 final DateTime date = ts?.toDate() ?? DateTime.now();
//                 final String formattedDate = DateFormat('d MMMM yyyy à HH:mm', 'fr_FR').format(date);

//                 return Card(
//                   elevation: 3,
//                   color: isRead ? Colors.white : Colors.orange.shade50,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   child: ListTile(
//                     contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//                     leading: Icon(
//                       isRead ? Icons.notifications_none : Icons.notifications_active,
//                       color: isRead ? Colors.grey : Colors.deepOrange,
//                       size: 32,
//                     ),
//                     title: Text(
//                       n['message'] ?? '',
//                       style: TextStyle(
//                         fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
//                         fontSize: 16,
//                         color: Colors.black87,
//                       ),
//                     ),
//                     subtitle: Text(formattedDate, style: TextStyle(color: Colors.grey[600])),
//                     onTap: () {
//                       docs[i].reference.update({'lu': true});
//                     },
//                   ),
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
