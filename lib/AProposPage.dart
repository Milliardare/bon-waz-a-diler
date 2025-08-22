import 'package:flutter/material.dart';

class AProposPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("À propos"),
        backgroundColor: Colors.green[700],
        centerTitle: true,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: screenWidth < 400 ? 16 : 24,
          vertical: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// Logo / Icône
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.storefront,
                size: screenWidth < 400 ? 70 : 90,
                color: Colors.green[700],
              ),
            ),
            const SizedBox(height: 20),

            /// Nom appli
            Text(
              "Bon Waz a Diler",
              style: TextStyle(
                fontSize: screenWidth < 400 ? 20 : 24,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            /// Slogan
            Text(
              "Achetez & vendez facilement près de chez vous",
              style: TextStyle(
                fontSize: screenWidth < 400 ? 14 : 16,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            /// Description
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  "Bienvenue sur Bon Waz a Diler !\n\n"
                  "Cette application vous permet d'acheter et vendre facilement vos produits localement.\n\n"
                  "📌 Ajoutez vos produits en quelques clics.\n"
                  "📌 Recherchez par catégories.\n"
                  "📌 Contactez les vendeurs directement via WhatsApp.\n\n"
                  "Version 1.0\n\n"
                  "Créé par l'entrepreneur Triphen.M/akanda/Gabon.",
                  style: TextStyle(
                    fontSize: screenWidth < 400 ? 14 : 15,
                    height: 1.6,
                    color: Colors.grey[800],
                  ),
                  textAlign: TextAlign.justify,
                ),
              ),
            ),
            const SizedBox(height: 24),

            /// Contact
            Card(
              color: Colors.green[50],
              elevation: 1,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: Icon(Icons.messenger,
                    color: Colors.green[700],
                    size: screenWidth < 400 ? 26 : 30),
                title: const Text(
                  "Besoin d'aide ?",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text("contacter nous sur pharmasgabon@gmail.com "),
                onTap: () {
                  // Ouvrir Messenger ou WhatsApp ici
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';

// class AProposPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],

//       appBar: AppBar(
//         title: const Text("À propos"),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
//       ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             /// Logo ou icône de présentation
//             Center(
//               child: Icon(
//                 Icons.storefront,
//                 size: 80,
//                 color: Colors.green[700],
//               ),
//             ),
//             const SizedBox(height: 16),

//             /// Titre
//             Center(
//               child: Text(
//                 "Bon Waz a Diler",
//                 style: TextStyle(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.green[700],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),

//             /// Slogan
//             Center(
//               child: Text(
//                 "Achetez & vendez facilement près de chez vous",
//                 style: TextStyle(
//                   fontSize: 15,
//                   color: Colors.grey[700],
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 20),

//             /// Description
//             Card(
//               elevation: 2,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Text(
//                   "Bienvenue sur Bon Waz a Diler !\n\n"
//                   "Cette application vous permet d'acheter et vendre facilement vos produits localement.\n\n"
//                   "📌 Ajoutez vos produits en quelques clics.\n"
//                   "📌 Recherchez par catégories.\n"
//                   "📌 Contactez les vendeurs directement via WhatsApp.\n\n"
//                   "Version 1.0\n\n"
//                   "Créé par l'entrepreneur Triphen M.",
//                   style: const TextStyle(fontSize: 15, height: 1.6),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),

//             /// Contact
//             Card(
//               color: Colors.green[50],
//               elevation: 1,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12)),
//               child: ListTile(
//                 leading: Icon(Icons.messenger, color: Colors.green[700], size: 30),
//                 title: const Text(
//                   "Besoin d'aide ?",
//                   style: TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: const Text("chercher triphen"),
//                 onTap: () {
//                   // Ici tu peux ouvrir WhatsApp directement
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';

// class AProposPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("À propos"),
//         backgroundColor: Colors.blue[700],
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Text(
//           "Bienvenue sur Bon Waz a Diler !\n\n"
//           "Cette application vous permet d'acheter et vendre facilement vos produits localement.\n"
//           "Vous pouvez ajouter un produit, le rechercher par catégorie, "
//           "et contacter le vendeur directement via WhatsApp.\n\n"
//           "Version 1.0\n\n"
//           "Créé par l'entrepreneur Triphen M.\n\n"
//           "Pour toute aide, contactez-nous via WhatsApp au +237 6XX XXX XXX.",
//           style: TextStyle(fontSize: 16, height: 1.5),
//         ),
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';

// class AProposPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("À propos"),
//         backgroundColor: Colors.blue[700],
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Text(
//           "Bienvenue sur Bon Waz a Diler !\n\n"
//           "Cette application vous permet d'acheter et vendre facilement vos produits localement.\n"
//           "Vous pouvez ajouter un produit, le rechercher par catégorie, "
//           "et contacter le vendeur directement via WhatsApp.\n\n"
//           "Version 1.0\n\n"
//           "Pour toute aide, contactez-nous via WhatsApp au +237 6XX XXX XXX.",
//           style: TextStyle(fontSize: 16, height: 1.5),
//         ),
//       ),
//     );
//   }
// }
