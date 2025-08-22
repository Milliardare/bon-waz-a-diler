import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'SimpleProductDetailPage.dart';

import 'AjouterArticlePage.dart';
// import 'AProposPage.dart';

class BoutiquePage extends StatefulWidget {
  @override
  _BoutiquePageState createState() => _BoutiquePageState();
}

class _BoutiquePageState extends State<BoutiquePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Toutes catégories';

  final List<String> _categories = [
    'Toutes catégories',
  'Électronique',
  'Mode & Vêtements',
  'Chaussures',
  'Accessoires',
  'Beauté & Soins',
  'Maison & Décoration',
  'Meubles',
  'Immobiliers',  // majuscule pour la cohérence + virgule ajoutée
  'Alimentation & Boissons',
  'Produits frais',
  'Animaux',
  'Jouets & Jeux',
  'Sports & Loisirs',
  'Outils & Bricolage',
  'Automobile & Moto',
  'Téléphonie & Tablettes',
  'Informatique & Gadgets',
  'Livres & Médias',
  'Bébés & Enfants',
  'Santé & Bien-être',
  'Art & Artisanat',
  'Musique & Instruments',
  'Vélos & Trottinettes',
  'Vêtements d\'extérieur',
  'Produits écologiques',
  'Services & Prestations',
  'Autres',
    // 'Toutes catégories',
    // 'Technologie',
    // 'Mode',
    // 'Maison',
    // 'Sport',
    // 'Alimentation',
    // 'Loisirs',
    // 'Autres',
  ];
  Widget _buildArticleCard(Map<String, dynamic> article) {
  final List<dynamic>? images = article['imagesUrls'];
  final String? imageUrl =
      (images != null && images.isNotEmpty) ? images[0] : null;

  // Conversion en List<String> pour l'envoyer dans SimpleProductDetailPage
  final List<String> imageList = images != null
      ? images.map((img) => img.toString()).toList()
      : [];

  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SimpleProductDetailPage(
            produit: article,        // on passe bien l'article
            images: imageList,       // liste des images converties
          ),
        ),
      );
    },
    child: Container(
      width: MediaQuery.of(context).size.width / 2 - 12,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade300,
            blurRadius: 5,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(12)),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    height: 140,
                    width: double.infinity,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 140,
                        color: Colors.grey[300],
                        child: const Center(
                            child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 140,
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image,
                            size: 60, color: Colors.grey),
                      );
                    },
                  )
                : Container(
                    height: 140,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported,
                        size: 60, color: Colors.grey),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article['titre'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                if (article['prix'] != null)
                  Text(
                    "${article['prix']} FCFA",
                    style: const TextStyle(
                        fontSize: 13, color: Colors.green),
                  ),
                if (article['auteurNom'] != null)
                  Text(
                    article['auteurNom'],
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}



  Widget _buildCategoryChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (_) => setState(() => _selectedCategory = cat),
              selectedColor: Colors.green[700],
              backgroundColor: Colors.grey[200],
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Market Place'),
        backgroundColor: Colors.blue.shade300,
        centerTitle: true,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.info_outline, size: 28, color: Colors.white),
          //   tooltip: "À propos",
          //   onPressed: () {
          //     Navigator.push(context, MaterialPageRoute(builder: (_) => AProposPage()));
          //   },
          // ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher un article...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                ),
                const SizedBox(height: 10),
                _buildCategoryChips(),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text(
                  "Ajouter un article",
                  style: TextStyle(
                    color: Colors.white,        // couleur du texte
                    fontWeight: FontWeight.bold, // texte en gras
                    fontSize: 17,                // taille du texte
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],           // couleur fond bouton
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  // si tu veux changer la couleur de l'icône aussi :
                  // foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AjouterArticlePage()));
                  // action bouton ici
                },
              ),

            
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('articles')
                  .orderBy('dateAjout', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final articles = snapshot.data!.docs.where((doc) {
                  final data = doc.data()! as Map<String, dynamic>;
                  final titre = (data['titre'] ?? '').toString().toLowerCase();
                  final categorie = (data['categorie'] ?? 'Autres');
                  final matchSearch = _searchQuery.isEmpty || titre.contains(_searchQuery);
                  final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;
                  return matchSearch && matchCategorie;
                }).toList();

                if (articles.isEmpty) {
                  return const Center(child: Text('Aucun article disponible'));
                }

                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: articles.map((doc) {
                        final data = doc.data()! as Map<String, dynamic>;
                        return _buildArticleCard(data);
                      }).toList(),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


  // Widget _buildArticleCard(Map<String, dynamic> article) {
  //   final List<dynamic>? images = article['imagesUrls'];
  //   final String? imageUrl = (images != null && images.isNotEmpty) ? images[0] : null;

  //   return GestureDetector(
  //      onTap: () {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(
  //       builder: (_) => SimpleProductDetailPage(
  //       produit: article,        // pas "articleData"
  //       images: imageList,       // la liste des images convertie en List<String>
  //     ),
 
  //     ),
  //   );
  
  // },
  //     // onTap: () {
  //     //   // Ici tu peux ajouter une navigation vers détail article si tu veux
  //     // },
  //     child: Container(
  //       width: MediaQuery.of(context).size.width / 2 - 12,
  //       decoration: BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.circular(12),
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.grey.shade300,
  //             blurRadius: 5,
  //             offset: const Offset(2, 2),
  //           ),
  //         ],
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           ClipRRect(
  //             borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
  //             child: imageUrl != null && imageUrl.isNotEmpty
  //                 ? Image.network(
  //                     imageUrl,
  //                     fit: BoxFit.cover,
  //                     height: 140,
  //                     width: double.infinity,
  //                     loadingBuilder: (context, child, loadingProgress) {
  //                       if (loadingProgress == null) return child;
  //                       return Container(
  //                         height: 140,
  //                         color: Colors.grey[300],
  //                         child: const Center(child: CircularProgressIndicator()),
  //                       );
  //                     },
  //                     errorBuilder: (context, error, stackTrace) {
  //                       return Container(
  //                         height: 140,
  //                         color: Colors.grey[300],
  //                         child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
  //                       );
  //                     },
  //                   )
  //                 : Container(
  //                     height: 140,
  //                     color: Colors.grey[300],
  //                     child: const Icon(Icons.image_not_supported, size: 60, color: Colors.grey),
  //                   ),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.all(8),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   article['titre'] ?? '',
  //                   maxLines: 1,
  //                   overflow: TextOverflow.ellipsis,
  //                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
  //                 ),
  //                 if (article['prix'] != null)
  //                   Text(
  //                     "${article['prix']} FCFA",
  //                     style: const TextStyle(fontSize: 13, color: Colors.green),
  //                   ),
  //                 if (article['auteurNom'] != null)
  //                   Text(
  //                     article['auteurNom'],
  //                     style: const TextStyle(fontSize: 12, color: Colors.grey),
  //                     maxLines: 1,
  //                     overflow: TextOverflow.ellipsis,
  //                   ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }


  //    onTap: () {
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (_) => SimpleDetai(
    //       articleData: article, // on envoie toutes les infos de ce produit
    //     ),
    //   ),
    // );

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';

// import 'AjouterArticlePage.dart';

// import 'AProposPage.dart';

// class BoutiquePage extends StatefulWidget {
//   @override
//   _BoutiquePageState createState() => _BoutiquePageState();
// }

// class _BoutiquePageState extends State<BoutiquePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedCategory = 'Toutes catégories';

//   final List<String> _categories = [
//     'Toutes catégories',
//     'Électronique',
//     'Mode & Vêtements',
//     'Chaussures',
//     'Accessoires',
//     'Beauté & Soins',
//     'Maison & Décoration',
//     'Meubles',
//     'Alimentation & Boissons',
//     'Produits frais',
//     'Animaux',
//     'Jouets & Jeux',
//     'Sports & Loisirs',
//     'Outils & Bricolage',
//     'Automobile & Moto',
//     'Autres'
//   ];

//   /// Carte produit stylisée
//   Widget _buildProductCard(Map<String, dynamic> p) {
//     return GestureDetector(
//       child: Container(
//         width: MediaQuery.of(context).size.width / 2 - 12,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//                 color: Colors.grey.shade300,
//                 blurRadius: 5,
//                 offset: const Offset(2, 2)),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             ClipRRect(
//               borderRadius:
//                   const BorderRadius.vertical(top: Radius.circular(12)),
//               child: p['imageUrl'] != null && p['imageUrl'] != ''
//                   ? Image.network(
//                       p['imageUrl'],
//                       fit: BoxFit.cover,
//                       height: 140,
//                       width: double.infinity,
//                     )
//                   : Container(
//                       height: 140,
//                       color: Colors.grey[300],
//                       child: const Icon(Icons.shopping_bag,
//                           size: 60, color: Colors.grey),
//                     ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     p['nom'] ?? '',
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style:
//                         const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                   ),
//                   if (p['prix'] != null)
//                     Text("${p['prix']} FCFA",
//                         style:
//                             const TextStyle(fontSize: 13, color: Colors.green)),
//                   if (p['vendeurNom'] != null)
//                     Text(
//                       p['vendeurNom'],
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Puces catégories stylisées
//   Widget _buildCategoryChips() {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children: _categories.map((cat) {
//           final isSelected = _selectedCategory == cat;
//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 6.0),
//             child: ChoiceChip(
//               label: Text(cat),
//               selected: isSelected,
//               onSelected: (_) => setState(() => _selectedCategory = cat),
//               selectedColor: Colors.green[700],
//               backgroundColor: Colors.grey[200],
//               labelStyle: TextStyle(
//                 color: isSelected ? Colors.white : Colors.black,
//                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],

//       /// Header
//       appBar: AppBar(
//         title: const Text('Boutique'),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
//         actions: [
         
//           IconButton(
//             icon: const Icon(Icons.info_outline, size: 28, color: Colors.white),
//             tooltip: "À propos",
//             onPressed: () {
//               Navigator.push(
//                   context, MaterialPageRoute(builder: (_) => AProposPage()));
//             },
//           ),
//         ],
//       ),

//       body: Column(
//         children: [
//           /// Recherche + Catégories + Bouton Ajouter
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               children: [
//                 TextField(
//                   controller: _searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Rechercher un produit...',
//                     prefixIcon: const Icon(Icons.search),
//                     filled: true,
//                     fillColor: Colors.white,
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   onChanged: (value) =>
//                       setState(() => _searchQuery = value.toLowerCase()),
//                 ),
//                 const SizedBox(height: 10),
//                 _buildCategoryChips(),
//                 const SizedBox(height: 10),

//                 /// Bouton Ajouter en bas de la recherche
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton.icon(
//                     icon: const Icon(Icons.add),
//                     label: const Text("Ajouter un produit"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green[700],
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10)),
//                     ),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                             builder: (_) => AjouterArticlePage()),
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           /// Liste produits
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('produits')
//                   .orderBy('dateAjout', descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final produits = snapshot.data!.docs.where((doc) {
//                   final data = doc.data()! as Map<String, dynamic>;
//                   final nom = (data['nom'] ?? '').toString().toLowerCase();
//                   final categorie = (data['categorie'] ?? 'Autres');
//                   final matchSearch =
//                       _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   final matchCategorie =
//                       _selectedCategory == 'Toutes catégories' ||
//                           categorie == _selectedCategory;
//                   return matchSearch && matchCategorie;
//                 }).toList();

//                 if (produits.isEmpty) {
//                   return const Center(child: Text('Aucun produit disponible'));
//                 }

//                 return SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 8),
//                     child: Wrap(
//                       spacing: 8,
//                       runSpacing: 8,
//                       children: produits.map((doc) {
//                         final p = doc.data()! as Map<String, dynamic>;
//                         return _buildProductCard(p);
//                       }).toList(),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'ajouterProduitPage.dart';
// import 'ProfilePage.dart';
// import 'AProposPage.dart';

// class BoutiquePage extends StatefulWidget {
//   @override
//   _BoutiquePageState createState() => _BoutiquePageState();
// }

// class _BoutiquePageState extends State<BoutiquePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedCategory = 'Toutes catégories';

//   final List<String> _categories = [
//     'Toutes catégories',
//     'Électronique',
//     'Mode & Vêtements',
//     'Chaussures',
//     'Accessoires',
//     'Beauté & Soins',
//     'Maison & Décoration',
//     'Meubles',
//     'Alimentation & Boissons',
//     'Produits frais',
//     'Animaux',
//     'Jouets & Jeux',
//     'Sports & Loisirs',
//     'Outils & Bricolage',
//     'Automobile & Moto',
//     'Autres'
//   ];

//   /// Ouvre la fiche produit
//   void _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return Padding(
//           padding: const EdgeInsets.all(20),
//           child: ListView(
//             shrinkWrap: true,
//             children: [
//               if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(
//                     produit['imageUrl'],
//                     height: 220,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               const SizedBox(height: 12),
//               Text(
//                 produit['nom'] ?? '',
//                 style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//               ),
//               if (produit['prix'] != null)
//                 Text(
//                   "${produit['prix']} FCFA",
//                   style: const TextStyle(
//                       fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600),
//                 ),
//               if (produit['vendeurNom'] != null)
//                 Text(
//                   'Vendu par ${produit['vendeurNom']}',
//                   style: const TextStyle(fontSize: 14, color: Colors.grey),
//                 ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 onPressed: () async {
//                   final numero = produit['vendeurWhatsApp'] ?? '';
//                   if (numero.isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text("Pas de numéro WhatsApp")),
//                     );
//                     return;
//                   }
//                   final nom = produit['nom'] ?? 'un produit';
//                   final message =
//                       Uri.encodeComponent("Bonjour, je suis intéressé par '$nom'.");
//                   final url = 'https://wa.me/$numero?text=$message';
//                   if (await canLaunchUrl(Uri.parse(url))) {
//                     await launchUrl(Uri.parse(url),
//                         mode: LaunchMode.externalApplication);
//                   }
//                 },
//                 icon: const Icon(Icons.chat),
//                 label: const Text('Contacter via WhatsApp'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green.shade700,
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(28)),
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   /// Carte produit stylisée
//   Widget _buildProductCard(Map<String, dynamic> p) {
//     return GestureDetector(
//       onTap: () => _ouvrirDetailsProduit(context, p),
//       child: Container(
//         width: MediaQuery.of(context).size.width / 2 - 12,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//                 color: Colors.grey.shade300, blurRadius: 5, offset: const Offset(2, 2)),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             /// Image
//             ClipRRect(
//               borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//               child: p['imageUrl'] != null && p['imageUrl'] != ''
//                   ? Image.network(
//                       p['imageUrl'],
//                       fit: BoxFit.cover,
//                       height: 140,
//                       width: double.infinity,
//                     )
//                   : Container(
//                       height: 140,
//                       color: Colors.grey[300],
//                       child: const Icon(Icons.shopping_bag,
//                           size: 60, color: Colors.grey),
//                     ),
//             ),

//             /// Infos produit
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     p['nom'] ?? '',
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                     style:
//                         const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                   ),
//                   if (p['prix'] != null)
//                     Text("${p['prix']} FCFA",
//                         style:
//                             const TextStyle(fontSize: 13, color: Colors.green)),
//                   if (p['vendeurNom'] != null)
//                     Text(
//                       p['vendeurNom'],
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Puces catégories stylisées
//   Widget _buildCategoryChips() {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children: _categories.map((cat) {
//           final isSelected = _selectedCategory == cat;
//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 6.0),
//             child: ChoiceChip(
//               label: Text(cat),
//               selected: isSelected,
//               onSelected: (_) => setState(() => _selectedCategory = cat),
//               selectedColor: Colors.green[700],
//               backgroundColor: Colors.grey[200],
//               labelStyle: TextStyle(
//                 color: isSelected ? Colors.white : Colors.black,
//                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],

//       /// Header
//       appBar: AppBar(
//         title: const Text('Boutique'),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.info, size: 30 ),
//             tooltip: "Profil",
//             onPressed: () {
//               Navigator.push(
//                   context, MaterialPageRoute(builder: (_) => ProfilePage()));
//             },
//           ),
//           IconButton(
//             icon: const Icon(Icons.info, size: 30), 
//             tooltip: "À propos",
//             onPressed: () {
//               Navigator.push(
//                   context, MaterialPageRoute(builder: (_) => AProposPage()));
//             },
//           ),
//         ],
//       ),

//       /// Bouton flottant
//       floatingActionButton: FloatingActionButton.extended(
//         backgroundColor: Colors.green[700],
//         icon: const Icon(Icons.add),
//         label: const Text("Ajouter"),
//         onPressed: () {
//           Navigator.push(context,
//               MaterialPageRoute(builder: (context) => AjouterProduitPage()));
//         },
//       ),

//       /// Contenu
//       body: Column(
//         children: [
//           /// Recherche + Catégories
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               children: [
//                 TextField(
//                   controller: _searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Rechercher un produit...',
//                     prefixIcon: const Icon(Icons.search),
//                     filled: true,
//                     fillColor: Colors.white,
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   onChanged: (value) =>
//                       setState(() => _searchQuery = value.toLowerCase()),
//                 ),
//                 const SizedBox(height: 10),
//                 _buildCategoryChips(),
//               ],
//             ),
//           ),

//           /// Liste produits
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('produits')
//                   .orderBy('dateAjout', descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final produits = snapshot.data!.docs.where((doc) {
//                   final data = doc.data()! as Map<String, dynamic>;
//                   final nom = (data['nom'] ?? '').toString().toLowerCase();
//                   final categorie = (data['categorie'] ?? 'Autres');
//                   final matchSearch =
//                       _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   final matchCategorie = _selectedCategory == 'Toutes catégories' ||
//                       categorie == _selectedCategory;
//                   return matchSearch && matchCategorie;
//                 }).toList();

//                 if (produits.isEmpty) {
//                   return const Center(child: Text('Aucun produit disponible'));
//                 }

//                 return SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 8),
//                     child: Wrap(
//                       spacing: 8,
//                       runSpacing: 8,
//                       children: produits.map((doc) {
//                         final p = doc.data()! as Map<String, dynamic>;
//                         return _buildProductCard(p);
//                       }).toList(),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'ajouterProduitPage.dart';
// import 'ProfilePage.dart';
// import 'AProposPage.dart';

// class BoutiquePage extends StatefulWidget {
//   @override
//   _BoutiquePageState createState() => _BoutiquePageState();
// }

// class _BoutiquePageState extends State<BoutiquePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedCategory = 'Toutes catégories';

//   final List<String> _categories = [
//     'Toutes catégories',
//     'Électronique',
//     'Mode & Vêtements',
//     'Chaussures',
//     'Accessoires',
//     'Beauté & Soins',
//     'Maison & Décoration',
//     'Meubles',
//     'Alimentation & Boissons',
//     'Produits frais',
//     'Animaux',
//     'Jouets & Jeux',
//     'Sports & Loisirs',
//     'Outils & Bricolage',
//     'Automobile & Moto',
//     'Autres'
//   ];

//   void _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(
//                     produit['imageUrl'],
//                     height: 220,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               const SizedBox(height: 12),
//               Text(
//                 produit['nom'] ?? '',
//                 style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//               ),
//               if (produit['prix'] != null)
//                 Text(
//                   "${produit['prix']} FCFA",
//                   style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600),
//                 ),
//               if (produit['vendeurNom'] != null)
//                 Text(
//                   'Vendu par ${produit['vendeurNom']}',
//                   style: const TextStyle(fontSize: 14, color: Colors.grey),
//                 ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 onPressed: () async {
//                   final numero = produit['vendeurWhatsApp'] ?? '';
//                   if (numero.isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text("Pas de numéro WhatsApp")),
//                     );
//                     return;
//                   }
//                   final nom = produit['nom'] ?? 'un produit';
//                   final message = Uri.encodeComponent("Bonjour, je suis intéressé par '$nom'.");
//                   final url = 'https://wa.me/$numero?text=$message';
//                   if (await canLaunchUrl(Uri.parse(url))) {
//                     await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                   }
//                 },
//                 icon: const Icon(Icons.chat),
//                 label: const Text('Contacter via WhatsApp'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green.shade700,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text('Boutique'),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.person),
//             tooltip: "Profil",
//             onPressed: () {
//               Navigator.push(context, MaterialPageRoute(builder: (_) => ProfilePage()));
//             },
//           ),
//           IconButton(
//             icon: const Icon(Icons.info),
//             tooltip: "À propos",
//             onPressed: () {
//               Navigator.push(context, MaterialPageRoute(builder: (_) => AProposPage()));
//             },
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         backgroundColor: Colors.green[700],
//         icon: const Icon(Icons.add),
//         label: const Text("Ajouter"),
//         onPressed: () {
//           Navigator.push(context, MaterialPageRoute(builder: (context) => AjouterProduitPage()));
//         },
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               children: [
//                 TextField(
//                   controller: _searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Rechercher un produit...',
//                     prefixIcon: const Icon(Icons.search),
//                     filled: true,
//                     fillColor: Colors.white,
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                   ),
//                   onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                 ),
//                 const SizedBox(height: 10),
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: _categories.map((cat) {
//                       final isSelected = _selectedCategory == cat;
//                       return Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 6.0),
//                         child: ChoiceChip(
//                           label: Text(cat),
//                           selected: isSelected,
//                           onSelected: (_) => setState(() => _selectedCategory = cat),
//                           selectedColor: Colors.green[700],
//                           backgroundColor: Colors.grey[200],
//                           labelStyle: TextStyle(
//                             color: isSelected ? Colors.white : Colors.black,
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('produits')
//                   .orderBy('dateAjout', descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//                 final produits = snapshot.data!.docs.where((doc) {
//                   final data = doc.data()! as Map<String, dynamic>;
//                   final nom = (data['nom'] ?? '').toString().toLowerCase();
//                   final categorie = (data['categorie'] ?? 'Autres');
//                   final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;
//                   return matchSearch && matchCategorie;
//                 }).toList();

//                 if (produits.isEmpty) {
//                   return const Center(child: Text('Aucun produit disponible'));
//                 }

//                 return SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 8),
//                     child: Wrap(
//                       spacing: 8,
//                       runSpacing: 8,
//                       children: produits.map((doc) {
//                         final p = doc.data()! as Map<String, dynamic>;
//                         return GestureDetector(
//                           onTap: () => _ouvrirDetailsProduit(context, p),
//                           child: Container(
//                             width: MediaQuery.of(context).size.width / 2 - 12,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(color: Colors.grey.shade300, blurRadius: 4, offset: const Offset(2, 2)),
//                               ],
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                   child: p['imageUrl'] != null && p['imageUrl'] != ''
//                                       ? Image.network(
//                                           p['imageUrl'],
//                                           fit: BoxFit.cover,
//                                           height: 130,
//                                           width: double.infinity,
//                                         )
//                                       : Container(
//                                           height: 130,
//                                           color: Colors.grey[300],
//                                           child: const Icon(Icons.shopping_bag, size: 60, color: Colors.grey),
//                                         ),
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         p['nom'] ?? '',
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                                       ),
//                                       if (p['prix'] != null)
//                                         Text("${p['prix']} FCFA",
//                                             style: const TextStyle(fontSize: 13, color: Colors.green)),
//                                       if (p['vendeurNom'] != null)
//                                         Text(
//                                           p['vendeurNom'],
//                                           style: const TextStyle(fontSize: 12, color: Colors.grey),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'ajouterProduitPage.dart';

// class BoutiquePage extends StatefulWidget {
//   @override
//   _BoutiquePageState createState() => _BoutiquePageState();
// }

// class _BoutiquePageState extends State<BoutiquePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedCategory = 'Toutes catégories';

//   final List<String> _categories = [
//     'Toutes catégories',
//     'Électronique',
//     'Mode & Vêtements',
//     'Chaussures',
//     'Accessoires',
//     'Beauté & Soins',
//     'Maison & Décoration',
//     'Meubles',
//     'Alimentation & Boissons',
//     'Produits frais',
//     'Animaux',
//     'Jouets & Jeux',
//     'Sports & Loisirs',
//     'Outils & Bricolage',
//     'Automobile & Moto',
//     'Autres'
//   ];

//   void _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                 ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(
//                     produit['imageUrl'],
//                     height: 220,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               const SizedBox(height: 12),
//               Text(
//                 produit['nom'] ?? '',
//                 style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//               ),
//               if (produit['prix'] != null)
//                 Text(
//                   "${produit['prix']} FCFA",
//                   style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600),
//                 ),
//               if (produit['vendeurNom'] != null)
//                 Text(
//                   'Vendu par ${produit['vendeurNom']}',
//                   style: const TextStyle(fontSize: 14, color: Colors.grey),
//                 ),
//               const SizedBox(height: 20),
//               ElevatedButton.icon(
//                 onPressed: () async {
//                   final numero = produit['vendeurWhatsApp'] ?? '';
//                   if (numero.isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text("Pas de numéro WhatsApp")),
//                     );
//                     return;
//                   }
//                   final nom = produit['nom'] ?? 'un produit';
//                   final message = Uri.encodeComponent("Bonjour, je suis intéressé par '$nom'.");
//                   final url = 'https://wa.me/$numero?text=$message';
//                   if (await canLaunchUrl(Uri.parse(url))) {
//                     await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                   }
//                 },
//                 icon: const Icon(Icons.chat),
//                 label: const Text('Contacter via WhatsApp'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green.shade700,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                   padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                 ),
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text('Boutique'),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
//       ),
//       floatingActionButton: FloatingActionButton.extended(
//         backgroundColor: Colors.green[700],
//         icon: const Icon(Icons.add),
//         label: const Text("Ajouter"),
//         onPressed: () {
//           Navigator.push(context, MaterialPageRoute(builder: (context) => AjouterProduitPage()));
//         },
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(12.0),
//             child: Column(
//               children: [
//                 TextField(
//                   controller: _searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Rechercher un produit...',
//                     prefixIcon: const Icon(Icons.search),
//                     filled: true,
//                     fillColor: Colors.white,
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                   ),
//                   onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                 ),
//                 const SizedBox(height: 10),
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: _categories.map((cat) {
//                       final isSelected = _selectedCategory == cat;
//                       return Padding(
//                         padding: const EdgeInsets.symmetric(horizontal: 6.0),
//                         child: ChoiceChip(
//                           label: Text(cat),
//                           selected: isSelected,
//                           onSelected: (_) => setState(() => _selectedCategory = cat),
//                           selectedColor: Colors.green[700],
//                           backgroundColor: Colors.grey[200],
//                           labelStyle: TextStyle(
//                             color: isSelected ? Colors.white : Colors.black,
//                           ),
//                         ),
//                       );
//                     }).toList(),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('produits')
//                   .orderBy('dateAjout', descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//                 final produits = snapshot.data!.docs.where((doc) {
//                   final data = doc.data()! as Map<String, dynamic>;
//                   final nom = (data['nom'] ?? '').toString().toLowerCase();
//                   final categorie = (data['categorie'] ?? 'Autres');
//                   final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;
//                   return matchSearch && matchCategorie;
//                 }).toList();

//                 if (produits.isEmpty) {
//                   return const Center(child: Text('Aucun produit disponible'));
//                 }

//                 return SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 8),
//                     child: Wrap(
//                       spacing: 8,
//                       runSpacing: 8,
//                       children: produits.map((doc) {
//                         final p = doc.data()! as Map<String, dynamic>;
//                         return GestureDetector(
//                           onTap: () => _ouvrirDetailsProduit(context, p),
//                           child: Container(
//                             width: MediaQuery.of(context).size.width / 2 - 12,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(color: Colors.grey.shade300, blurRadius: 4, offset: const Offset(2, 2)),
//                               ],
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                   child: p['imageUrl'] != null && p['imageUrl'] != ''
//                                       ? Image.network(
//                                           p['imageUrl'],
//                                           fit: BoxFit.cover,
//                                           height: 130,
//                                           width: double.infinity,
//                                         )
//                                       : Container(
//                                           height: 130,
//                                           color: Colors.grey[300],
//                                           child: const Icon(Icons.shopping_bag, size: 60, color: Colors.grey),
//                                         ),
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         p['nom'] ?? '',
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                                       ),
//                                       if (p['prix'] != null)
//                                         Text("${p['prix']} FCFA",
//                                             style: const TextStyle(fontSize: 13, color: Colors.green)),
//                                       if (p['vendeurNom'] != null)
//                                         Text(
//                                           p['vendeurNom'],
//                                           style: const TextStyle(fontSize: 12, color: Colors.grey),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
