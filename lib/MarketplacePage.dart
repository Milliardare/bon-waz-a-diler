
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; // en haut

import 'OnboardingPage.dart';
import 'BoutiquePage.dart';
import 'ajouterProduitPage.dart';
import 'productDetailPage.dart';
import 'ProfilePage.dart';
import 'AProposPage.dart';
import 'NotificationPage.dart';


class MarketplacePage extends StatefulWidget {
  @override
  _MarketplacePageState createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'Toutes catégories';
final List<String> categories = [
  'Toutes catégories',
  'Électronique',
  'Mode & Vêtements',
  'Chaussures',
  'Accessoires',
  'Beauté & Soins',
  'Maison & Décoration',
  'Meubles',
  'Immobiliers',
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
];
String getTimeAgo(Timestamp timestamp) {
  final date = timestamp.toDate().toLocal(); // ← conversion en heure locale
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inMinutes < 1) return "À l'instant";
  if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
  if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
  if (difference.inDays == 1) return "Hier";
  return "Il y a ${difference.inDays} jours";
}


     Widget buildProduitImage(String? imageUrl, {double? height}) {
  final screenHeight = MediaQuery.of(context).size.height;
  final imageHeight = height ?? screenHeight * 0.3; // 30% de la hauteur de l'écran par défaut

  if (imageUrl == null || imageUrl.isEmpty) {
    return Image.asset(
      'assets/images/bonwaz.png',
      fit: BoxFit.cover,
      width: double.infinity,
      height: imageHeight,
    );
  }
  return Image.network(
    imageUrl,
    fit: BoxFit.cover,
    width: double.infinity,
    height: imageHeight,
    loadingBuilder: (context, child, progress) {
      if (progress == null) return child;
      return Container(
        height: imageHeight,
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator()),
      );
    },
    errorBuilder: (context, error, stack) {
      return Image.asset(
        'assets/images/bonwaz.png',
        fit: BoxFit.cover,
        width: double.infinity,
        height: imageHeight,
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => OnboardingPage()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: const Text('Bon Waz a Dilers'),
          backgroundColor: Colors.green[700],
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.person,
              size: 24,
              color: Colors.white, // ← couleur blanch
              
              ),
              tooltip: "Profil",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfilePage()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.info_outline,
               size: 24,
               color: Colors.white, // ← couleur blanch
               
               ),
              // Augmente la taille ici (par défaut c’est 24)
              tooltip: "À propos",
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AProposPage()),
                );
              },
            ),
            // IconButton(
            //   icon: const Icon(Icons.info_outline,
            //    size: 24,
            //    color: Colors.white, // ← couleur blanch
               
            //    ),
            //   // Augmente la taille ici (par défaut c’est 24)
            //   tooltip: "Notification",
            //   onPressed: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (_) => NotificationPage()),
            //     );
            //   },
            // ),
            const BlinkingIconButton(), // ← bouton clignotant

            
          ],
        ),
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            FloatingActionButton.extended(
              heroTag: "btnBoutique",
              backgroundColor: Colors.blue.shade300, // bleu clair

              icon: const Icon(Icons.store),
              label: const Text("Market Place"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BoutiquePage()),
                );
              },
            ),
           
          ],
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // 🔍 Barre de recherche
              Padding(
                  padding: const EdgeInsets.all(8.0),
                    child: Center(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.95, // 95% de la largeur de l'écran
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Rechercher un produit...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                        ),
                      ),
                    ),
                                  // padding: const EdgeInsets.all(8.0),
                // child: Center(
                //   child: SizedBox(
                //     width: 800,
                //     child: TextField(
                //       controller: _searchController,
                //       decoration: InputDecoration(
                //         hintText: 'Rechercher un produit...',
                //         prefixIcon: const Icon(Icons.search),
                //         filled: true,
                //         fillColor: Colors.white,
                //         border: OutlineInputBorder(
                //             borderRadius: BorderRadius.circular(12)),
                //       ),
                //       onChanged: (value) =>
                //           setState(() => _searchQuery = value.toLowerCase()),
                //     ),
                    
                    
                //   ),
                // ),
              ),
                              // 🔖 Catégories
                SizedBox(
                                  height: MediaQuery.of(context).size.width < 400 ? 40 : 50, // plus petit sur mobile
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = category == _selectedCategory;
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width < 400 ? 4 : 6),
                        child: ChoiceChip(
                          label: Text(
                            category,
                            style: TextStyle(
                              fontSize: MediaQuery.of(context).size.width < 400 ? 12 : 14, // texte plus petit sur mobile
                              color: isSelected ? Colors.white : Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          selectedColor: Colors.blue.shade300,
                          backgroundColor: Colors.grey[300],
                        ),
                      );
                    },
                  ),

                ),
                const SizedBox(height: 10),


              // 📢 Zone pour publier
              Container(
                 color: Colors.white,
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
  child: Column(  // <-- remplacer Row par Column ici
    crossAxisAlignment: CrossAxisAlignment.stretch, // pour prendre toute la largeur
    children: [
      Row(
        children: [
                        CircleAvatar(
                  radius: MediaQuery.of(context).size.width < 400 ? 16 : 20, // plus petit sur mobile
                  backgroundColor: Colors.green[300],
                  child: const Icon(Icons.person, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AjouterProduitPage()),
                      );
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: MediaQuery.of(context).size.width < 400 ? 8 : 10,
                        horizontal: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "Écrivez quelque chose...",
                        style: TextStyle(color: Colors.black54, fontSize: 15),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  iconSize: MediaQuery.of(context).size.width < 400 ? 20 : 24,
                  icon: const Icon(Icons.photo, color: Colors.green),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AjouterProduitPage()),
                    );
                  },
                ),
    
        ],
      ),

      const SizedBox(height: 12), // un peu d’espace entre les deux sections

      GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BoutiquePage()),
          );
        },
        child: Container(

           padding: const EdgeInsets.symmetric(vertical:4, horizontal: 8),
  decoration: BoxDecoration(
    color: Colors.blue.shade300, // bleu clair

    // color: Colors.orange.shade700,
    borderRadius: BorderRadius.circular(18),
  ),
  alignment: Alignment.center,
  child: Row(
    mainAxisSize: MainAxisSize.min,  // taille min pour que le container s’adapte au contenu
    mainAxisAlignment: MainAxisAlignment.center,
    children: const [
      Icon(Icons.store, color: Colors.black),
      SizedBox(width: 8), // espace entre icône et texte
      Text(
        "Market Place",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color.fromARGB(255, 0, 0, 0),
          fontSize: 18,
          fontWeight: FontWeight.w400,
          fontFamily: 'Roboto',
        ),
      ),
    ],
  ),
             
                 
          ),
                ),
              ],
  ),
    
              ),

              const SizedBox(height: 6),

              // 📦 Liste des produits
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('produits')
                    .orderBy('dateAjout', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final produits = snapshot.data!.docs.where((doc) {
                  final data = doc.data()! as Map<String, dynamic>;
                  final nom = (data['nom'] ?? '').toString().toLowerCase();
                  final categorie = (data['categorie'] ?? 'Autres').toString();
                  final matchesSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
                  final matchesCategory = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;
                  return matchesSearch && matchesCategory;
                }).toList();

                  // final produits = snapshot.data!.docs.where((doc) {
                  //   final data = doc.data()! as Map<String, dynamic>;
                  //   final nom = (data['nom'] ?? '').toString().toLowerCase();
                  //   return _searchQuery.isEmpty || nom.contains(_searchQuery);
                  // }).toList();
                  if (produits.isEmpty) {
                    return const Center(child: Text('Aucun produit disponible'));
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: produits.length,
                    separatorBuilder: (context, index) => Divider(
                      color: Colors.grey.shade300,
                      thickness: 1,
                      height: 16,
                      indent: 8,
                      endIndent: 8,
                    ),
                    itemBuilder: (context, index) {
                      final p = produits[index].data()! as Map<String, dynamic>;
                      // final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';//la c est pour le bouton supprimer ca verifie  le proprietraire de la publication.. donc si je suprime le bouton supprimer je supprime aussi cela
                      final images = (p['imagesUrls'] as List<dynamic>?)
                              ?.map((e) => e.toString())
                              .toList() ??
                          [];
                      
                  // Récupération de l'utilisateur connecté
                  final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
                  final auteurId = p['userId'] ?? ''; // ID de celui qui a posté le produit    

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailPage(
                                produit: p,
                                images: images,
                                produitId: produits[index].id,
                              ),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 👤 Vendeur
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor: Colors.green[200],
                                      backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
                                          ? NetworkImage(p['photoUrl'])
                                          : null,
                                      child: (p['photoUrl'] == null || p['photoUrl'] == '')
                                          ? const Icon(Icons.person, color: Colors.white)
                                          : null,
                                    ),
                                    const SizedBox(width: 25),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(p['vendeurNom'] ?? 'Anonyme',
                                            style: const TextStyle(fontWeight: FontWeight.bold)),
                                        GestureDetector(
                                          onTap: () {
                                            final numero = p['vendeurWhatsApp'];
                                            if (numero != null && numero.toString().isNotEmpty) {
                                              final url = 'https://wa.me/$numero';
                                              launchUrl(Uri.parse(url));
                                            }
                                          },
                                          child: Text(
                                            p['vendeurWhatsApp'] != null && p['vendeurWhatsApp'].toString().isNotEmpty
                                                ? "${p['vendeurWhatsApp']}"
                                                : "WhatsApp : Non renseigné",
                                            style: const TextStyle(
                                              fontSize: 15,
                                              color: Colors.blueAccent,
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              ),

                              // 📝 Infos produit
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p['nom'] ?? '',
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        
                                    // 🔹 Affichage de la catégorie
                                    if (p['categorie'] != null && p['categorie'].toString().isNotEmpty)
                                      Text(
                                        p['categorie'],
                                        style: const TextStyle(fontSize: 14, color: Colors.orange, fontWeight: FontWeight.w500),
                                      ),
                                         if (p['prix'] != null)
                                      Text("${p['prix']} FCFA",
                                          style: const TextStyle(color: Colors.green, fontSize: 14)),
                                    const SizedBox(height: 4),
                                    Text(p['description'] ?? '',
                                        style: const TextStyle(fontSize: 14, color: Colors.black87)),
                                        const SizedBox(height: 4),


                                         // 🌟 Date de publication
                                    if (p['dateAjout'] != null)
                                      Text(
                                        getTimeAgo(p['dateAjout']),
                                        style:  TextStyle(fontSize: 13, color: Colors.blue.shade300),
                                      ),
                                        
                                      // 🌟 Date de publication

                                      // if (p['dateAjout'] != null)
                                      //   Text(
                                      //     "Publié le: ${p['dateAjout'].toDate().day}/${p['dateAjout'].toDate().month}/${p['dateAjout'].toDate().year} ${p['dateAjout'].toDate().hour}:${p['dateAjout'].toDate().minute.toString().padLeft(2,'0')}",
                                      //     style: const TextStyle(fontSize: 12, color: Colors.grey),
                                      //   ),
                                            ],
                                ),
                              ),

                              // 📷 Images produit
                              if (images.isNotEmpty)
                                Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: images.length == 1
                                      ? buildProduitImage(images.first, height: 250)
                                      : LayoutBuilder(
                                          builder: (context, constraints) {
                                            // On calcule combien de colonnes selon la largeur disponible
                                            int crossAxisCount = (constraints.maxWidth / 120).floor();
                                            if (crossAxisCount < 2) crossAxisCount = 2;

                                            return SizedBox(
                                              height: ((images.length / crossAxisCount).ceil()) * 120.0, // hauteur dynamique
                                              child: GridView.builder(
                                                physics: const NeverScrollableScrollPhysics(),
                                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: crossAxisCount,
                                                  mainAxisSpacing: 4,
                                                  crossAxisSpacing: 4,
                                                ),
                                                itemCount: images.length > 6 ? 6 : images.length,
                                                itemBuilder: (context, i) {
                                                  final imageUrl = images[i];
                                                  return ClipRRect(
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: buildProduitImage(imageUrl, height: 120),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        ),

                                  // padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  // child: images.length == 1
                                  //     ? buildProduitImage(images.first, height: 250)
                                  //     : SizedBox(
                                  //         height: 120,
                                  //         child: GridView.builder(
                                  //           physics: const NeverScrollableScrollPhysics(),
                                  //           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  //             crossAxisCount: 3,
                                  //             mainAxisSpacing: 4,
                                  //             crossAxisSpacing: 4,
                                  //           ),
                                  //           itemCount: images.length > 6 ? 6 : images.length,
                                  //           itemBuilder: (context, i) {
                                  //             final imageUrl = images[i];
                                  //             return ClipRRect(
                                  //               borderRadius: BorderRadius.circular(8),
                                  //               child: buildProduitImage(imageUrl, height: 120),
                                  //             );
                                  //           },
                                  //         ),
                                  //       ),
                                ),

                      
                       // 📌 Barre d’actions sous chaque produit
                        Container(
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: Colors.grey.shade300)),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // Likes
                              Flexible(
                                child: StreamBuilder<DocumentSnapshot>(
                                  stream: FirebaseFirestore.instance
                                      .collection('produits')
                                      .doc(produits[index].id)
                                      .snapshots(),
                                  builder: (context, snapshotLike) {
                                    if (!snapshotLike.hasData) return const SizedBox();
                                    final data = snapshotLike.data!.data() as Map<String, dynamic>;
                                    final likes = data['likes'] ?? 0;
                                    final likedBy = List<String>.from(data['likedBy'] ?? []);
                                    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
                                    final isLiked = likedBy.contains(currentUserId);
                                    

                                    return TextButton.icon(
                                      onPressed: () async {
                                        if (currentUserId.isEmpty) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text("Connectez-vous pour liker")),
                                          );
                                          return;
                                        }
                                        if (!isLiked) {
                                          await FirebaseFirestore.instance
                                              .collection('produits')
                                              .doc(produits[index].id)
                                              .update({
                                            'likes': FieldValue.increment(1),
                                            'likedBy': FieldValue.arrayUnion([currentUserId]),
                                          });
                                        }
                                      },
                                      icon: Icon(Icons.favorite, color: isLiked ? Colors.red : Colors.grey),
                                      label: FittedBox(child: Text("$likes Likes", style: const TextStyle(color: Colors.black87))),
                                    );
                                  },
                                ),
                              ),

                              // Commenter
                              Flexible(
                                child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailPage(
                                          produit: p,
                                          images: images,
                                          produitId: produits[index].id,
                                        ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.chat_bubble_outline, color: Colors.black54),
                                  label: StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance
                                        .collection('produits')
                                        .doc(produits[index].id)
                                        .collection('commentaires')
                                        .snapshots(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) return const Text("...");
                                      final count = snapshot.data!.docs.length;
                                      return Text(
                                        "$count commentaire${count > 1 ? 's' : ''}",
                                        style: const TextStyle(color: Colors.black87),
                                      );
                                    },
                                  ),
                                ),
                              ),

                                // child: FittedBox(
                                //   fit: BoxFit.scaleDown,
                                //   child: TextButton.icon(
                                //     onPressed: () {
                                //       Navigator.push(
                                //         context,
                                //         MaterialPageRoute(
                                //           builder: (_) => ProductDetailPage(
                                //             produit: p,
                                //             images: images,
                                //             produitId: produits[index].id,
                                //           ),
                                //         ),
                                //       );
                                //     },
                                //     icon: const Icon(Icons.chat_bubble_outline, color: Colors.black54),
                                //     label: const Text("Commenter", style: TextStyle(color: Colors.black87)),
                                    
                                //   ),
                                // ),
                              ),

                              // Contacter
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: TextButton.icon(
                                    onPressed: () {
                                      final numero = p['vendeurWhatsApp'];
                                      if (numero != null && numero.toString().isNotEmpty) {
                                        final url = 'https://wa.me/$numero';
                                        launchUrl(Uri.parse(url));
                                      }
                                    },
                                    icon: const Icon(Icons.messenger, color: Colors.green),
                                    label: const Text("Contacter", style: TextStyle(color: Colors.black87)),
                                  ),
                                ),
                              ),

                                // Partager
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: TextButton.icon(
                                      onPressed: () {
                                        final produitLien = p['lien'] ?? 'https://tonsite.com/produit/${produits[index].id}';
                                        final message = Uri.encodeComponent("Regarde ce produit intéressant : $produitLien");
                                        final whatsappUrl = "https://wa.me/?text=$message";
                                        launchUrl(Uri.parse(whatsappUrl));
                                      },
                                      icon: const Icon(Icons.share_outlined, color: Colors.black54),
                                      label: const Text("Partager", style: TextStyle(color: Colors.black87)),
                                    ),
                                  ),
                                ),
                                                        // ----------------- Bouton Supprimer pour l'auteur seulement -----------------
                          if (currentUserId == auteurId)
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: TextButton.icon(
                                  onPressed: () async {
                                    // Confirmation avant suppression
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text("Supprimer la publication"),
                                        content: const Text("Voulez-vous vraiment supprimer cette publication ?"),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Annuler")),
                                          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Supprimer")),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      await FirebaseFirestore.instance.collection('produits').doc(produits[index].id).delete();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Publication supprimée")),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  label: const Text("Supprimer", style: TextStyle(color: Colors.red)),
                                ),
                              ),
                            ),

                              ],


                            ),
                           ),
                           ],
                            ),
                             ),
                          
                        
                      );
                  
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// ca c est le bouton de notification pour qu il bouge et clignote quoi.. jesper que tu comprend 
class BlinkingIconButton extends StatefulWidget {
  const BlinkingIconButton({Key? key}) : super(key: key);

  @override
  _BlinkingIconButtonState createState() => _BlinkingIconButtonState();
}

class _BlinkingIconButtonState extends State<BlinkingIconButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final int fakeUnreadCount = 3; // compteur fictif

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat(reverse: true); // effet clignotant
    _animation = Tween<double>(begin: 0.5, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        FadeTransition(
          opacity: _animation,
          child: IconButton(
            icon: const Icon(
              Icons.notifications,
              size: 28,
              color: Colors.white,
            ),
            tooltip: "Notifications",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => NotificationPage()),
              );
            },
          ),
        ),
        if (fakeUnreadCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$fakeUnreadCount',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}






// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart'; 
// import 'package:firebase_auth/firebase_auth.dart'; // en haut

// import 'OnboardingPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';
// import 'productDetailPage.dart';
// import 'ProfilePage.dart';
// import 'AProposPage.dart';
// import 'NotificationsPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   Widget buildProduitImage(String? imageUrl, {double height = 250}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, progress) {
//         if (progress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stack) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => OnboardingPage()),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Bon Waz a Dilers'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.person,
//               size: 24,
//               color: Colors.white, // ← couleur blanch
              
//               ),
//               tooltip: "Profil",
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ProfilePage()),
//                 );
//               },
//             ),
//             IconButton(
//               icon: const Icon(Icons.info_outline,
//                size: 24,
//                color: Colors.white, // ← couleur blanch
               
//                ),
//               // Augmente la taille ici (par défaut c’est 24)
//               tooltip: "À propos",
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AProposPage()),
//                 );
//               },
//             ),
//              IconButton(
//               icon: const Icon(Icons.notifications,
//               size: 24,
//               color: Colors.white, // ← couleur blanch
//               ),
//               // icon: const Icon(Icons.notifi),
//               tooltip: "notification",
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => NotificationsPage()),
//                 );
//               },
//             ),
//           ],
//         ),
//         floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             FloatingActionButton.extended(
//               heroTag: "btnBoutique",
//               backgroundColor: Colors.orange.shade700,
//               icon: const Icon(Icons.store),
//               label: const Text("Market Place"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => BoutiquePage()),
//                 );
//               },
//             ),
           
//           ],
//         ),
//         body: SingleChildScrollView(
//           physics: const BouncingScrollPhysics(),
//           child: Column(
//             children: [
//               // 🔍 Barre de recherche
//               Padding(
//                 padding: const EdgeInsets.all(8.0),
//                 child: Center(
//                   child: SizedBox(
//                     width: 800,
//                     child: TextField(
//                       controller: _searchController,
//                       decoration: InputDecoration(
//                         hintText: 'Rechercher un produit...',
//                         prefixIcon: const Icon(Icons.search),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                       ),
//                       onChanged: (value) =>
//                           setState(() => _searchQuery = value.toLowerCase()),
//                     ),
//                   ),
//                 ),
//               ),

//               // 📢 Zone pour publier
//               Container(
//                  color: Colors.white,
//   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//   child: Column(  // <-- remplacer Row par Column ici
//     crossAxisAlignment: CrossAxisAlignment.stretch, // pour prendre toute la largeur
//     children: [
//       Row(
//         children: [
//           CircleAvatar(
//             backgroundColor: Colors.green[300],
//             child: const Icon(Icons.person, color: Colors.white),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                 );
//               },
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[200],
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Text(
//                   "Écrivez quelque chose...",
//                   style: TextStyle(color: Colors.black54, fontSize: 15),
//                 ),
//               ),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.photo, color: Colors.green),
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//               );
//             },
//           ),
//         ],
//       ),

//       const SizedBox(height: 12), // un peu d’espace entre les deux sections

//       GestureDetector(
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (_) => BoutiquePage()),
//           );
//         },
//         child: Container(

//            padding: const EdgeInsets.symmetric(vertical:4, horizontal: 8),
//   decoration: BoxDecoration(
//     color: Colors.orange.shade700,
//     borderRadius: BorderRadius.circular(18),
//   ),
//   alignment: Alignment.center,
//   child: Row(
//     mainAxisSize: MainAxisSize.min,  // taille min pour que le container s’adapte au contenu
//     mainAxisAlignment: MainAxisAlignment.center,
//     children: const [
//       Icon(Icons.store, color: Colors.black),
//       SizedBox(width: 8), // espace entre icône et texte
//       Text(
//         "Market Place",
//         textAlign: TextAlign.center,
//         style: TextStyle(
//           color: Color.fromARGB(255, 0, 0, 0),
//           fontSize: 18,
//           fontWeight: FontWeight.w400,
//           fontFamily: 'Roboto',
//         ),
//       ),
//     ],
//   ),
             
                 
//           ),
//                 ),
//               ],
//   ),
    
//               ),

//               const SizedBox(height: 6),

//               // 📦 Liste des produits
//               StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }
//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();
//                   if (produits.isEmpty) {
//                     return const Center(child: Text('Aucun produit disponible'));
//                   }
//                   return ListView.separated(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: produits.length,
//                     separatorBuilder: (context, index) => Divider(
//                       color: Colors.grey.shade300,
//                       thickness: 1,
//                       height: 16,
//                       indent: 8,
//                       endIndent: 8,
//                     ),
//                     itemBuilder: (context, index) {
//                       final p = produits[index].data()! as Map<String, dynamic>;
//                       // final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';//la c est pour le bouton supprimer ca verifie  le proprietraire de la publication.. donc si je suprime le bouton supprimer je supprime aussi cela
//                       final images = (p['imagesUrls'] as List<dynamic>?)
//                               ?.map((e) => e.toString())
//                               .toList() ??
//                           [];

//                       return GestureDetector(
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => ProductDetailPage(
//                                 produit: p,
//                                 images: images,
//                                 produitId: produits[index].id,
//                               ),
//                             ),
//                           );
//                         },
//                         child: Card(
//                           margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12)),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // 👤 Vendeur
//                               Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Row(
//                                   children: [
//                                     CircleAvatar(
//                                       radius: 20,
//                                       backgroundColor: Colors.green[200],
//                                       backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                                           ? NetworkImage(p['photoUrl'])
//                                           : null,
//                                       child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                                           ? const Icon(Icons.person, color: Colors.white)
//                                           : null,
//                                     ),
//                                     const SizedBox(width: 25),
//                                     Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(p['vendeurNom'] ?? 'Anonyme',
//                                             style: const TextStyle(fontWeight: FontWeight.bold)),
//                                         GestureDetector(
//                                           onTap: () {
//                                             final numero = p['vendeurWhatsApp'];
//                                             if (numero != null && numero.toString().isNotEmpty) {
//                                               final url = 'https://wa.me/$numero';
//                                               launchUrl(Uri.parse(url));
//                                             }
//                                           },
//                                           child: Text(
//                                             p['vendeurWhatsApp'] != null && p['vendeurWhatsApp'].toString().isNotEmpty
//                                                 ? "${p['vendeurWhatsApp']}"
//                                                 : "WhatsApp : Non renseigné",
//                                             style: const TextStyle(
//                                               fontSize: 15,
//                                               color: Colors.blueAccent,
//                                               decoration: TextDecoration.underline,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     )
//                                   ],
//                                 ),
//                               ),

//                               // 📝 Infos produit
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(p['nom'] ?? '',
//                                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                                     if (p['prix'] != null)
//                                       Text("${p['prix']} FCFA",
//                                           style: const TextStyle(color: Colors.green, fontSize: 14)),
//                                     const SizedBox(height: 4),
//                                     Text(p['description'] ?? '',
//                                         style: const TextStyle(fontSize: 14, color: Colors.black87)),
//                                   ],
//                                 ),
//                               ),

//                               // 📷 Images produit
//                               if (images.isNotEmpty)
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                                   child: images.length == 1
//                                       ? buildProduitImage(images.first, height: 250)
//                                       : SizedBox(
//                                           height: 120,
//                                           child: GridView.builder(
//                                             physics: const NeverScrollableScrollPhysics(),
//                                             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                               crossAxisCount: 3,
//                                               mainAxisSpacing: 4,
//                                               crossAxisSpacing: 4,
//                                             ),
//                                             itemCount: images.length > 6 ? 6 : images.length,
//                                             itemBuilder: (context, i) {
//                                               final imageUrl = images[i];
//                                               return ClipRRect(
//                                                 borderRadius: BorderRadius.circular(8),
//                                                 child: buildProduitImage(imageUrl, height: 120),
//                                               );
//                                             },
//                                           ),
//                                         ),
//                                 ),

                      
                              
//                       // 📌 Barre d’actions sous chaque produit
//                       Container(
//                         decoration: BoxDecoration(
//                           border: Border(top: BorderSide(color: Colors.grey.shade300)),
//                         ),
//                         padding: const EdgeInsets.symmetric(vertical: 4),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceAround,
//                           children: [



                            
//                         // Dans ta Row des boutons :
//                         StreamBuilder<DocumentSnapshot>(
//                           stream: FirebaseFirestore.instance
//                               .collection('produits')
//                               .doc(produits[index].id)
//                               .snapshots(),
//                           builder: (context, snapshotLike) {
//                             if (!snapshotLike.hasData) {
//                               return const SizedBox();
//                             }
//                             final data = snapshotLike.data!.data() as Map<String, dynamic>;
//                             final likes = data['likes'] ?? 0;
//                             final likedBy = List<String>.from(data['likedBy'] ?? []);
//                             final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

//                             final isLiked = likedBy.contains(currentUserId);

//                             return TextButton.icon(
//                               onPressed: () async {
//                                 if (currentUserId.isEmpty) {
//                                   // Si pas connecté
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(content: Text("Connectez-vous pour liker")),
//                                   );
//                                   return;
//                                 }
//                                 if (!isLiked) {
//                                   await FirebaseFirestore.instance
//                                       .collection('produits')
//                                       .doc(produits[index].id)
//                                       .update({
//                                     'likes': FieldValue.increment(1),
//                                     'likedBy': FieldValue.arrayUnion([currentUserId]),
//                                   });
//                                 }
//                               },
//                               icon: Icon(
//                                 Icons.favorite,
//                                 color: isLiked ? Colors.red : Colors.grey,
//                               ),
//                               label: Text("$likes Likes",
//                                   style: const TextStyle(color: Colors.black87)),
//                             );
//                           },
//                          ),
//                             TextButton.icon(
//                               onPressed: () {
//                                     Navigator.push(
//                                       context,
//                                       MaterialPageRoute(
//                                         builder: (_) => ProductDetailPage(
//                                           produit: p,
//                                           images: images,
//                                           produitId: produits[index].id,
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                   icon: const Icon(Icons.chat_bubble_outline, color: Colors.black54),
//                                   label: const Text("Commenter", style: TextStyle(color: Colors.black87)),
//                                                               // onPressed: () {
                         
//                             ),
//                             TextButton.icon(
//                               onPressed: () {
//                                 final numero = p['vendeurWhatsApp'];
//                                 if (numero != null && numero.toString().isNotEmpty) {
//                                   final url = 'https://wa.me/$numero';
//                                   launchUrl(Uri.parse(url));
//                                 }
//                               },
//                               icon: const Icon(Icons.messenger, color: Colors.green),
//                               label: const Text("contacter", style: TextStyle(color: Colors.black87)),
//                             ),
//                             TextButton.icon(
//                                 onPressed: () {
//                               final produitLien = p['lien'] ?? 'https://tonsite.com/produit/${produits[index].id}';
//                               final message = Uri.encodeComponent("Regarde ce produit intéressant : $produitLien");
//                               final whatsappUrl = "https://wa.me/?text=$message";

//                               launchUrl(Uri.parse(whatsappUrl));
//                             },
//                             icon: const Icon(Icons.share_outlined, color: Colors.black54),
//                             label: const Text("Partager", style: TextStyle(color: Colors.black87)),
                              
//                             ),
                                                      
                           
//                                ],

//                                 ),
//                                 ),

//                                 // const SizedBox(height: 6),

//                               const SizedBox(height: 6),
//                             ],
//                           ),
//                         ),
//                       );
                  
//                     },
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }







// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart'; 
// import 'OnboardingPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';
// import 'productDetailPage.dart';
// import 'ProfilePage.dart';
// import 'AProposPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   Widget buildProduitImage(String? imageUrl, {double height = 250}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, progress) {
//         if (progress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stack) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => OnboardingPage()),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Bon Waz a Dilers'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.person),
//               tooltip: "Profil",
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => ProfilePage()),
//                 );
//               },
//             ),
//             IconButton(
//               icon: const Icon(Icons.info_outline),
//               tooltip: "À propos",
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AProposPage()),
//                 );
//               },
//             ),
//           ],
//         ),
//         floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             FloatingActionButton.extended(
//               heroTag: "btnBoutique",
//               backgroundColor: Colors.orange.shade700,
//               icon: const Icon(Icons.store),
//               label: const Text("Boutique"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => BoutiquePage()),
//                 );
//               },
//             ),
//             const SizedBox(height: 12),
//             FloatingActionButton.extended(
//               heroTag: "btnAjouter",
//               backgroundColor: Colors.green,
//               icon: const Icon(Icons.add),
//               label: const Text("Ajouter"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                 );
//               },
//             ),
//           ],
//         ),
//         body: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Center(
//                 child: SizedBox(
//                   width: 400,
//                   child: TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       hintText: 'Rechercher un produit...',
//                       prefixIcon: const Icon(Icons.search),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                     ),
//                     onChanged: (value) =>
//                         setState(() => _searchQuery = value.toLowerCase()),
//                   ),
//                 ),
//               ),
//             ),
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     backgroundColor: Colors.green[300],
//                     child: const Icon(Icons.person, color: Colors.white),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                         );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 10, horizontal: 14),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           "Écrivez quelque chose...",
//                           style: TextStyle(color: Colors.black54, fontSize: 15),
//                         ),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.photo, color: Colors.green),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 6),
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }
//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();
//                   if (produits.isEmpty) {
//                     return const Center(child: Text('Aucun produit disponible'));
//                   }
//                   return ListView.separated(
//                     itemCount: produits.length,
//                     separatorBuilder: (context, index) => Divider(
//                       color: Colors.grey.shade300,
//                       thickness: 1,
//                       height: 16,
//                       indent: 8,
//                       endIndent: 8,
//                     ),
//                     itemBuilder: (context, index) {
//                       final p = produits[index].data()! as Map<String, dynamic>;
//                       final images = (p['imagesUrls'] as List<dynamic>?)
//                               ?.map((e) => e.toString())
//                               .toList() ??
//                           [];
//                       return GestureDetector(
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => ProductDetailPage(
//                                 produit: p,
//                                 images: images,
//                                 produitId: produits[index].id,
//                               ),
//                             ),
//                           );
//                         },
//                         child: Card(
//                           margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12)),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Padding(
//                                 padding: const EdgeInsets.all(8.0),
//                                 child: Row(
//                                   children: [
//                                     CircleAvatar(
//                                       radius: 25,
//                                       backgroundColor: Colors.green[200],
//                                       backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                                           ? NetworkImage(p['photoUrl'])
//                                           : null,
//                                       child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                                           ? const Icon(Icons.person, color: Colors.white)
//                                           : null,
//                                     ),
//                                     const SizedBox(width: 8),
//                                     Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(p['vendeurNom'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold)),
//                                         GestureDetector(
//                                           onTap: () {
//                                             final numero = p['vendeurWhatsApp'];
//                                             if (numero != null && numero.toString().isNotEmpty) {
//                                               final url = 'https://wa.me/$numero';
//                                               launchUrl(Uri.parse(url));
//                                             }
//                                           },
//                                           child: Text(
//                                             p['vendeurWhatsApp'] != null && p['vendeurWhatsApp'].toString().isNotEmpty
//                                                 ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                                                 : "WhatsApp : Non renseigné",
//                                             style: const TextStyle(
//                                               fontSize: 13,
//                                               color: Colors.blueAccent,
//                                               decoration: TextDecoration.underline,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     )
//                                   ],
//                                 ),
//                               ),
//                               Padding(
//                                 padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(p['nom'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                                     if (p['prix'] != null)
//                                       Text("${p['prix']} FCFA", style: const TextStyle(color: Colors.green, fontSize: 14)),
//                                     const SizedBox(height: 4),
//                                     Text(p['description'] ?? '', style: const TextStyle(fontSize: 14, color: Colors.black87)),
//                                   ],
//                                 ),
//                               ),
//                               if (images.isNotEmpty)
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                                   child: SizedBox(
//                                     height: 120,
//                                     child: GridView.builder(
//                                       physics: const NeverScrollableScrollPhysics(),
//                                       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                         crossAxisCount: 2,
//                                         mainAxisSpacing: 4,
//                                         crossAxisSpacing: 4,
//                                       ),
//                                       itemCount: images.length > 4 ? 4 : images.length,
//                                       itemBuilder: (context, index) {
//                                         final imageUrl = images[index];
//                                         return Stack(
//                                           fit: StackFit.expand,
//                                           children: [
//                                             ClipRRect(
//                                               borderRadius: BorderRadius.circular(8),
//                                               child: buildProduitImage(imageUrl, height: 120),
//                                             ),
//                                             if (index == 3 && images.length > 4)
//                                               Container(
//                                                 decoration: BoxDecoration(
//                                                   color: Colors.black54,
//                                                   borderRadius: BorderRadius.circular(8),
//                                                 ),
//                                                 child: Center(
//                                                   child: Text(
//                                                     '+${images.length - 4}',
//                                                     style: const TextStyle(
//                                                       color: Colors.white,
//                                                       fontSize: 24,
//                                                       fontWeight: FontWeight.bold,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ),
//                                           ],
//                                         );
//                                       },
//                                     ),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:carousel_slider/carousel_slider.dart' as cs;
// import 'package:url_launcher/url_launcher.dart'; 
// // import 'loginPage.dart';
// import 'OnboardingPage.dart';

// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';
// import 'productDetailPage.dart';
// import 'ProfilePage.dart';
// import 'AProposPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   int _currentImageIndex = 0;

//   Widget buildProduitImage(String? imageUrl, {double height = 250}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, progress) {
//         if (progress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stack) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => OnboardingPage()),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(


          
//             title: const Text('Bon Waz a Dilers'),
//   backgroundColor: Colors.green[700],
//   centerTitle: true,
//   actions: [
//     IconButton(
//       icon: const Icon(Icons.person),
//       tooltip: "Profil",
//       onPressed: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => ProfilePage()), // Ta page profil
//         );
//       },
//     ),
//     IconButton(
//       icon: const Icon(Icons.info_outline),
//       tooltip: "À propos",
//       onPressed: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => AProposPage()), // Ta page à propos
//         );
//       },
//     ),
//   ],
//         ),

//         floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             FloatingActionButton.extended(
//               heroTag: "btnBoutique",
//               backgroundColor: Colors.orange.shade700,
//               icon: const Icon(Icons.store),
//               label: const Text("Boutique"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => BoutiquePage()),
//                 );
//               },
//             ),
//             const SizedBox(height: 12),
//             FloatingActionButton.extended(
//               heroTag: "btnAjouter",
//               backgroundColor: Colors.green,
//               icon: const Icon(Icons.add),
//               label: const Text("Ajouter"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                 );
//               },
//             ),
//           ],
//         ),

//         body: Column(
//           children: [
//             // Barre de recherche
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un produit...',
//                   prefixIcon: const Icon(Icons.search),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onChanged: (value) =>
//                     setState(() => _searchQuery = value.toLowerCase()),
//               ),
//             ),

//             // Bloc "Publication rapide"
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     backgroundColor: Colors.green[300],
//                     child: const Icon(Icons.person, color: Colors.white),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (_) => AjouterProduitPage()),
//                         );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 10, horizontal: 14),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           "Écrivez quelque chose...",
//                           style: TextStyle(color: Colors.black54, fontSize: 15),
//                         ),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.photo, color: Colors.green),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                             builder: (_) => AjouterProduitPage()),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 6),

//             // Liste des produits
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(
//                         child: Text('Aucun produit disponible'));
//                   }


//                                           return ListView.separated(
//                                         itemCount: produits.length,
//                             separatorBuilder: (context, index) => Divider(
//                               color: Colors.grey.shade300,
//                               thickness: 1,
//                               height: 16,
//                               indent: 8,
//                               endIndent: 8,
//                             ),
//                             itemBuilder: (context, index) {
//                               final p = produits[index].data()! as Map<String, dynamic>;
//                               final images = (p['imagesUrls'] as List<dynamic>?)
//                                       ?.map((e) => e.toString())
//                                       .toList() ??
//                                   [];

//                               return GestureDetector(
//                                 onTap: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (_) => ProductDetailPage(
//                                         produit: p,
//                                         images: images,
//                                         produitId: produits[index].id, // ID Firestore pour les commentaires
//                                       ),
//                                     ),
//                                   );
//                                 },
//                                 child: Card(
//                                   margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                                   shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(12)),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       // 🔹 Infos vendeur
//                                       Padding(
//                                         padding: const EdgeInsets.all(8.0),
//                                         child: Row(
//                                           children: [
//                                             CircleAvatar(
//                                               radius: 25,
//                                               backgroundColor: Colors.green[200],
//                                               backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                                                   ? NetworkImage(p['photoUrl'])
//                                                   : null,
//                                               child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                                                   ? const Icon(Icons.person, color: Colors.white)
//                                                   : null,
//                                             ),
//                                             const SizedBox(width: 8),
//                                             Column(
//                                               crossAxisAlignment: CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   p['vendeurNom'] ?? 'Anonyme',
//                                                   style: const TextStyle(fontWeight: FontWeight.bold),
//                                                 ),
//                                                 GestureDetector(
//                                                   onTap: () {
//                                                     final numero = p['vendeurWhatsApp'];
//                                                     if (numero != null && numero.toString().isNotEmpty) {
//                                                       final url = 'https://wa.me/$numero';
//                                                       launchUrl(Uri.parse(url));
//                                                     }
//                                                   },
//                                                   child: Text(
//                                                     p['vendeurWhatsApp'] != null &&
//                                                             p['vendeurWhatsApp'].toString().isNotEmpty
//                                                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                                                         : "WhatsApp : Non renseigné",
//                                                     style: const TextStyle(
//                                                       fontSize: 13,
//                                                       color: Colors.blueAccent,
//                                                       decoration: TextDecoration.underline,
//                                                     ),
//                                                   ),
//                                                 ),
//                                               ],
//                                             )
//                                           ],
//                                         ),
//                                       ),

//                                       // 🔹 Infos produit
//                                       Padding(
//                                         padding:
//                                             const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
//                                         child: Column(
//                                           crossAxisAlignment: CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               p['nom'] ?? '',
//                                               style: const TextStyle(
//                                                   fontWeight: FontWeight.bold, fontSize: 16),
//                                             ),
//                                             if (p['prix'] != null)
//                                               Text(
//                                                 "${p['prix']} FCFA",
//                                                 style:
//                                                     const TextStyle(color: Colors.green, fontSize: 14),
//                                               ),
//                                             const SizedBox(height: 4),
//                                             Text(
//                                               p['description'] ?? '',
//                                               style: const TextStyle(
//                                                   fontSize: 14, color: Colors.black87),
//                                             ),
//                                           ],
//                                         ),
//                                       ),

//                                       // 🔹 Carrousel d’images


//                                       // Remplace cette partie :
// // if (images.isNotEmpty)
// //   cs.CarouselSlider(...)

//                                   if (images.isNotEmpty)
//                                     Padding(
//                                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                                       child: SizedBox(
//                                         height: 120,
//                                         child: GridView.builder(
//                                           physics: const NeverScrollableScrollPhysics(),
//                                           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                             crossAxisCount: 2, // 2 images par ligne
//                                             mainAxisSpacing: 4,
//                                             crossAxisSpacing: 4,
//                                           ),
//                                           itemCount: images.length > 4 ? 4 : images.length,
//                                           itemBuilder: (context, index) {
//                                             final imageUrl = images[index];
//                                             return Stack(
//                                               fit: StackFit.expand,
//                                               children: [
//                                                 ClipRRect(
//                                                   borderRadius: BorderRadius.circular(8),
//                                                   child: buildProduitImage(imageUrl, height: 120),
//                                                 ),
//                                                 if (index == 3 && images.length > 4)
//                                                   Container(
//                                                     decoration: BoxDecoration(
//                                                       color: Colors.black54,
//                                                       borderRadius: BorderRadius.circular(8),
//                                                     ),
//                                                     child: Center(
//                                                       child: Text(
//                                                         '+${images.length - 4}',
//                                                         style: const TextStyle(
//                                                           color: Colors.white,
//                                                           fontSize: 24,
//                                                           fontWeight: FontWeight.bold,
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ),
//                                               ],
//                                             );
//                                           },
//                                         ),
//                                       ),
//                                     ),

//                                       // if (images.isNotEmpty)
//                                       //   cs.CarouselSlider(
//                                       //     options: cs.CarouselOptions(
//                                       //       height: 250,
//                                       //       viewportFraction: 1.0,
//                                       //       enlargeCenterPage: false,
//                                       //       enableInfiniteScroll: false,
//                                       //       onPageChanged: (index, reason) {
//                                       //         setState(() {
//                                       //           _currentImageIndex = index;
//                                       //         });
//                                       //       },
//                                       //     ),
//                                       //     items: images.map((imgUrl) {
//                                       //       return ClipRRect(
//                                       //         borderRadius: const BorderRadius.only(
//                                       //           topLeft: Radius.circular(0),
//                                       //           topRight: Radius.circular(0),
//                                       //         ),
//                                       //         child: buildProduitImage(imgUrl, height: 250),
//                                       //       );
//                                       //     }).toList(),
//                                       //   ),
//                                     ],
//                                   ),
//                                 ),
//                               );
//                             },
//                             );
                            

//                   // return ListView.builder(
//                   //   itemCount: produits.length,
//                   //   itemBuilder: (context, index) {
//                   //     final p =
//                   //         produits[index].data()! as Map<String, dynamic>;
//                   //     final images = (p['imagesUrls'] as List<dynamic>?)
//                   //             ?.map((e) => e.toString())
//                   //             .toList() ??
//                   //         [];

//                   //     return GestureDetector(
//                   //       onTap: () {
//                   //         Navigator.push(
//                   //           context,
//                   //           MaterialPageRoute(
//                   //             builder: (_) => ProductDetailPage(
//                   //               produit: p,
//                   //               images: images,
//                   //               //  produitId: produits[index].id, // <-- ici tu passes l'ID du doc Firestore
//                   //             ),
//                   //           ),
//                   //         );
//                   //       },
//                   //       child: Card(
//                   //         margin: const EdgeInsets.symmetric(
//                   //             horizontal: 8, vertical: 6),
//                   //         shape: RoundedRectangleBorder(
//                   //             borderRadius: BorderRadius.circular(12)),
//                   //         child: Column(
//                   //           crossAxisAlignment: CrossAxisAlignment.start,
//                   //           children: [
//                   //             // Infos vendeur
//                   //             Padding(
//                   //                padding: const EdgeInsets.all(8.0),
//                   //      child: Row(
//                   //             children: [
//                   //                CircleAvatar(
//                   //                radius: 25,
//                   //           backgroundColor: Colors.green[200],
//                   //       backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                   //       ? NetworkImage(p['photoUrl'])
//                   //      : null,
//                   //         child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                   //        ? const Icon(Icons.person, color: Colors.white)
//                   //       : null,
//                   //         ),
//                   //           const SizedBox(width: 8),
//                   //          Column(
//                   //          crossAxisAlignment: CrossAxisAlignment.start,
//                   //          children: [
//                   //                       Text(
//                   //                   p['vendeurNom'] ?? 'Anonyme',
//                   //                     style: const TextStyle(fontWeight: FontWeight.bold),
//                   //                         ),
//                   //                     GestureDetector(
//                   //     onTap: () {
//                   //       final numero = p['vendeurWhatsApp'];
//                   //       if (numero != null && numero.toString().isNotEmpty) {
//                   //         final url = 'https://wa.me/$numero';
//                   //         launchUrl(Uri.parse(url));
//                   //       }
//                   //     },
//                   //                             child: Text(
//                   //                     p['vendeurWhatsApp'] != null && p['vendeurWhatsApp'].toString().isNotEmpty
//                   //                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                   //                         : "WhatsApp : Non renseigné",
//                   //                     style: const TextStyle(
//                   //                       fontSize: 13,
//                   //                       color: Colors.blueAccent,
//                   //                       decoration: TextDecoration.underline,
//                   //                     ),
//                   //                   ),
//                   //                 ),
//                   //               ],
//                   //             )
//                   //           ],
//                   //         ),
                     
//                   //             ),

//                   //             // Infos produit AVANT les images
//                   //             Padding(
//                   //               padding: const EdgeInsets.symmetric(
//                   //                   horizontal: 12.0, vertical: 6),
//                   //               child: Column(
//                   //                 crossAxisAlignment: CrossAxisAlignment.start,
//                   //                 children: [
//                   //                   Text(
//                   //                     p['nom'] ?? '',
//                   //                     style: const TextStyle(
//                   //                         fontWeight: FontWeight.bold,
//                   //                         fontSize: 16),
//                   //                   ),
//                   //                   if (p['prix'] != null)
//                   //                     Text(
//                   //                       "${p['prix']} FCFA",
//                   //                       style: const TextStyle(
//                   //                           color: Colors.green, fontSize: 14),
//                   //                     ),
//                   //                   const SizedBox(height: 4),
//                   //                   Text(
//                   //                     p['description'] ?? '',
//                   //                     style: const TextStyle(
//                   //                         fontSize: 14, color: Colors.black87),
//                   //                   ),
//                   //                 ],
//                   //               ),
//                   //             ),

//                   //             // Carrousel
//                   //             if (images.isNotEmpty)
//                   //               cs.CarouselSlider(
//                   //                 options: cs.CarouselOptions(
//                   //                   height: 250,
//                   //                   viewportFraction: 1.0,
//                   //                   enlargeCenterPage: false,
//                   //                   enableInfiniteScroll: false,
//                   //                   onPageChanged: (index, reason) {
//                   //                     setState(() {
//                   //                       _currentImageIndex = index;
//                   //                     });
//                   //                   },
//                   //                 ),
//                   //                 items: images.map((imgUrl) {
//                   //                   return ClipRRect(
//                   //                     borderRadius: const BorderRadius.only(
//                   //                       topLeft: Radius.circular(0),
//                   //                       topRight: Radius.circular(0),
//                   //                     ),
//                   //                     child: buildProduitImage(imgUrl,
//                   //                         height: 250),
//                   //                   );
//                   //                 }).toList(),
//                   //               ),
//                   //           ],
//                   //         ),
//                   //       ),
//                   //     );
//                   //   },
//                   // );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:carousel_slider/carousel_slider.dart' as cs;
// import 'loginPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';
// import 'productDetailPage.dart'; // Page détails produit

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   /// Image produit avec image par défaut
//   Widget buildProduitImage(String? imageUrl, {double height = 200}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, progress) {
//         if (progress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stack) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => LoginPage()),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),

//         /// --- Boutons flottants ---
//         floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             FloatingActionButton.extended(
//               heroTag: "btnBoutique",
//               backgroundColor: Colors.orange.shade700,
//               icon: const Icon(Icons.store),
//               label: const Text("Boutique"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => BoutiquePage()),
//                 );
//               },
//             ),
//             const SizedBox(height: 12),
//             FloatingActionButton.extended(
//               heroTag: "btnAjouter",
//               backgroundColor: Colors.green,
//               icon: const Icon(Icons.add),
//               label: const Text("Ajouter"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                 );
//               },
//             ),
//           ],
//         ),

//         body: Column(
//           children: [
//             /// --- Barre de recherche ---
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un produit...',
//                   prefixIcon: const Icon(Icons.search),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onChanged: (value) =>
//                     setState(() => _searchQuery = value.toLowerCase()),
//               ),
//             ),

//             /// --- Bloc "Publication rapide" ---
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     backgroundColor: Colors.green[300],
//                     child: const Icon(Icons.person, color: Colors.white),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (_) => AjouterProduitPage()),
//                         );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 10, horizontal: 14),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           "Écrivez quelque chose...",
//                           style: TextStyle(color: Colors.black54, fontSize: 15),
//                         ),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.photo, color: Colors.green),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                             builder: (_) => AjouterProduitPage()),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 6),

//             /// --- Liste des produits ---
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(
//                         child: Text('Aucun produit disponible'));
//                   }

//                   return ListView.builder(
//                     itemCount: produits.length,
//                     itemBuilder: (context, index) {
//                       final p =
//                           produits[index].data()! as Map<String, dynamic>;
//                       final images = (p['imagesUrls'] as List<dynamic>?)
//                               ?.map((e) => e.toString())
//                               .toList() ??
//                           [];

//                       return GestureDetector(
//                         onTap: () {
//                           Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                               builder: (_) => ProductDetailPage(
//                                 produit: p,
//                                 images: images,
//                               ),
//                             ),
//                           );
//                         },
//                         child: Card(
//                           margin: const EdgeInsets.symmetric(
//                               horizontal: 8, vertical: 6),
//                           shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12)),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               ListTile(
//                                 leading: CircleAvatar(
//                                   backgroundColor: Colors.green,
//                                   child: const Icon(Icons.person,
//                                       color: Colors.white),
//                                 ),
//                                 title: Text(p['vendeurNom'] ?? 'Anonyme'),
//                                 subtitle:
//                                     Text(p['categorie'] ?? 'Sans catégorie'),
//                               ),

//                               /// --- Carrousel si plusieurs images ---
//                               if (images.isNotEmpty)
//                                 cs.CarouselSlider(
//                                   options: cs.CarouselOptions(
//                                     height: 200,
//                                     enlargeCenterPage: true,
//                                     enableInfiniteScroll: false,
//                                   ),
//                                   items: images.map((imgUrl) {
//                                     return ClipRRect(
//                                       borderRadius: BorderRadius.circular(12),
//                                       child: buildProduitImage(imgUrl),
//                                     );
//                                   }).toList(),
//                                 ),

//                               /// --- Infos produit ---
//                               Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       p['nom'] ?? '',
//                                       style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 16),
//                                     ),
//                                     if (p['prix'] != null)
//                                       Text(
//                                         "${p['prix']} FCFA",
//                                         style: const TextStyle(
//                                             color: Colors.green, fontSize: 14),
//                                       ),
//                                     const SizedBox(height: 6),
//                                     Text(
//                                       p['description'] ?? '',
//                                       style: const TextStyle(
//                                           fontSize: 14, color: Colors.black87),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'loginPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   /// Afficher image produit avec fallback
//   Widget buildProduitImage(String? imageUrl, {double height = 200}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//             context, MaterialPageRoute(builder: (context) => LoginPage()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),

//         /// --- Boutons flottants visibles ---
//         floatingActionButton: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             FloatingActionButton.extended(
//               heroTag: "btnBoutique",
//               backgroundColor: Colors.orange.shade700,
//               icon: const Icon(Icons.store),
//               label: const Text("Boutique"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (context) => BoutiquePage()),
//                 );
//               },
//             ),
//             const SizedBox(height: 12),
//             FloatingActionButton.extended(
//               heroTag: "btnAjouter",
//               backgroundColor: Colors.green,
//               icon: const Icon(Icons.add),
//               label: const Text("Ajouter"),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => AjouterProduitPage()),
//                 );
//               },
//             ),
//           ],
//         ),

//         body: Column(
//           children: [
//             /// --- Barre de recherche ---
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un produit...',
//                   prefixIcon: const Icon(Icons.search),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onChanged: (value) =>
//                     setState(() => _searchQuery = value.toLowerCase()),
//               ),
//             ),

//             /// --- Bloc "Publication rapide" ---
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//               child: Row(
//                 children: [
//                   CircleAvatar(
//                     backgroundColor: Colors.green[300],
//                     child: const Icon(Icons.person, color: Colors.white),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (_) => AjouterProduitPage()),
//                         );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 10, horizontal: 14),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           "Écrivez quelque chose...",
//                           style: TextStyle(color: Colors.black54, fontSize: 15),
//                         ),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.photo, color: Colors.green),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                             builder: (_) => AjouterProduitPage()),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 6),

//             /// --- Liste des produits Firestore ---
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(
//                         child: Text('Aucun produit disponible'));
//                   }

//                   return ListView.builder(
//                     itemCount: produits.length,
//                     itemBuilder: (context, index) {
//                       final p =
//                           produits[index].data()! as Map<String, dynamic>;
//                       return Card(
//                         margin: const EdgeInsets.symmetric(
//                             horizontal: 8, vertical: 6),
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.green,
//                                 child: const Icon(Icons.person,
//                                     color: Colors.white),
//                               ),
//                               title: Text(p['vendeurNom'] ?? 'Anonyme'),
//                               subtitle:
//                                   Text(p['categorie'] ?? 'Sans catégorie'),
//                             ),
//                             if (p['imagesUrls'] != null && p['imagesUrls'].isNotEmpty)
//                              ClipRRect(
//                                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                  child: buildProduitImage(p['imagesUrls'][0]), // On prend la première image
//                                   ),

//                             // if (p['imageUrl'] != null && p['imageUrl'] != '')
//                             //   ClipRRect(
//                             //     borderRadius: const BorderRadius.vertical(
//                             //         top: Radius.circular(12)),
//                             //     child: buildProduitImage(p['imageUrl']),
//                             //   ),
//                             Padding(
//                               padding: const EdgeInsets.all(12.0),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     p['nom'] ?? '',
//                                     style: const TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 16),
//                                   ),
//                                   if (p['prix'] != null)
//                                     Text(
//                                       "${p['prix']} FCFA",
//                                       style: const TextStyle(
//                                           color: Colors.green, fontSize: 14),
//                                     ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     p['description'] ?? '',
//                                     style: const TextStyle(
//                                         fontSize: 14, color: Colors.black87),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'loginPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   /// Afficher image produit avec fallback
//   Widget buildProduitImage(String? imageUrl, {double height = 200}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//             context, MaterialPageRoute(builder: (context) => LoginPage()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.store),
//               tooltip: "Voir Boutique",
//               onPressed: () {
//                 Navigator.push(context,
//                     MaterialPageRoute(builder: (context) => BoutiquePage()));
//               },
//             ),
//           ],
//         ),

//         body: Column(
//           children: [
//             /// --- Barre de recherche ---
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un produit...',
//                   prefixIcon: const Icon(Icons.search),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onChanged: (value) =>
//                     setState(() => _searchQuery = value.toLowerCase()),
//               ),
//             ),

//             /// --- Bloc "Publication rapide" comme Facebook ---
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//               child: Row(
//                 children: [
//                   /// Avatar
//                   CircleAvatar(
//                     backgroundColor: Colors.green[300],
//                     child: const Icon(Icons.person, color: Colors.white),
//                   ),
//                   const SizedBox(width: 8),

//                   /// Champ "Écrivez quelque chose..."
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                               builder: (_) => AjouterProduitPage()),
//                         );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             vertical: 10, horizontal: 14),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[200],
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           "Écrivez quelque chose...",
//                           style: TextStyle(color: Colors.black54, fontSize: 15),
//                         ),
//                       ),
//                     ),
//                   ),

//                   /// Icône photo
//                   IconButton(
//                     icon: const Icon(Icons.photo, color: Colors.green),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                             builder: (_) => AjouterProduitPage()),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 6),

//             /// --- Liste des produits Firestore ---
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(
//                         child: Text('Aucun produit disponible'));
//                   }

//                   return ListView.builder(
//                     itemCount: produits.length,
//                     itemBuilder: (context, index) {
//                       final p =
//                           produits[index].data()! as Map<String, dynamic>;
//                       return Card(
//                         margin: const EdgeInsets.symmetric(
//                             horizontal: 8, vertical: 6),
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             /// Info vendeur
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.green,
//                                 child: const Icon(Icons.person,
//                                     color: Colors.white),
//                               ),
//                               title: Text(p['vendeurNom'] ?? 'Anonyme'),
//                               subtitle:
//                                   Text(p['categorie'] ?? 'Sans catégorie'),
//                             ),

//                             /// Image produit
//                             if (p['imageUrl'] != null && p['imageUrl'] != '')
//                               ClipRRect(
//                                 borderRadius: const BorderRadius.vertical(
//                                     top: Radius.circular(12)),
//                                 child: buildProduitImage(p['imageUrl']),
//                               ),

//                             /// Nom + prix + description
//                             Padding(
//                               padding: const EdgeInsets.all(12.0),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     p['nom'] ?? '',
//                                     style: const TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 16),
//                                   ),
//                                   if (p['prix'] != null)
//                                     Text(
//                                       "${p['prix']} FCFA",
//                                       style: const TextStyle(
//                                           color: Colors.green, fontSize: 14),
//                                     ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     p['description'] ?? '',
//                                     style: const TextStyle(
//                                         fontSize: 14, color: Colors.black87),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'loginPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   /// Afficher image produit avec fallback
//   Widget buildProduitImage(String? imageUrl, {double height = 200}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: const Icon(Icons.store),
//               tooltip: "Voir Boutique",
//               onPressed: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (context) => BoutiquePage()));
//               },
//             ),
//           ],
//         ),

//         /// Bouton flottant "Ajouter produit"
//         floatingActionButton: FloatingActionButton.extended(
//           backgroundColor: Colors.green,
//           icon: const Icon(Icons.add),
//           label: const Text("Ajouter un produit"),
//           onPressed: () {
//             Navigator.push(context, MaterialPageRoute(builder: (_) => AjouterProduitPage()));
//           },
//         ),

//         body: Column(
//           children: [
//             /// Recherche sur toute la largeur
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: TextField(
//                 controller: _searchController,
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un produit...',
//                   prefixIcon: const Icon(Icons.search),
//                   filled: true,
//                   fillColor: Colors.white,
//                   border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//               ),
//             ),

//             /// Liste produits
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(child: Text('Aucun produit disponible'));
//                   }

//                   return ListView.builder(
//                     itemCount: produits.length,
//                     itemBuilder: (context, index) {
//                       final p = produits[index].data()! as Map<String, dynamic>;
//                       return Card(
//                         margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             /// Info vendeur
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.green,
//                                 child: const Icon(Icons.person, color: Colors.white),
//                               ),
//                               title: Text(p['vendeurNom'] ?? 'Anonyme'),
//                               subtitle: Text(p['categorie'] ?? 'Sans catégorie'),
//                             ),

//                             /// Image
//                             if (p['imageUrl'] != null && p['imageUrl'] != '')
//                               ClipRRect(
//                                 borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                 child: buildProduitImage(p['imageUrl']),
//                               ),

//                             /// Nom + prix + description
//                             Padding(
//                               padding: const EdgeInsets.all(12.0),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     p['nom'] ?? '',
//                                     style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                                   ),
//                                   if (p['prix'] != null)
//                                     Text(
//                                       "${p['prix']} FCFA",
//                                       style: const TextStyle(color: Colors.green, fontSize: 14),
//                                     ),
//                                   const SizedBox(height: 6),
//                                   Text(
//                                     p['description'] ?? '',
//                                     style: const TextStyle(fontSize: 14, color: Colors.black87),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'loginPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   /// Afficher image produit avec fallback
//   Widget buildProduitImage(String? imageUrl, {double height = 200}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/images/bonwaz.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     }
//     return Image.network(
//       imageUrl,
//       fit: BoxFit.cover,
//       width: double.infinity,
//       height: height,
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Container(
//           height: height,
//           color: Colors.grey[200],
//           child: const Center(child: CircularProgressIndicator()),
//         );
//       },
//       errorBuilder: (context, error, stackTrace) {
//         return Image.asset(
//           'assets/images/bonwaz.png',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: height,
//         );
//       },
//     );
//   }

//   /// Ouvrir détails produit
//   Future<void> _ouvrirDetailsProduit(
//     BuildContext context,
//     String produitId,
//     Map<String, dynamic> produit,
//   ) async {
//     final commentaireController = TextEditingController();

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.85,
//           maxChildSize: 0.95,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: EdgeInsets.only(
//                 left: 20,
//                 right: 20,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//                 top: 20,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: buildProduitImage(produit['imageUrl'], height: 220),
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     produit['nom'] ?? '',
//                     style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                   ),
//                   if (produit['prix'] != null)
//                     Text(
//                       "${produit['prix']} FCFA",
//                       style: const TextStyle(
//                         fontSize: 18,
//                         color: Colors.green,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   const SizedBox(height: 6),
//                   if (produit['vendeurNom'] != null)
//                     Text(
//                       'Vendu par ${produit['vendeurNom']}',
//                       style: const TextStyle(fontSize: 14, color: Colors.grey),
//                     ),
//                   const SizedBox(height: 12),
//                   Text(
//                     produit['description'] ?? '',
//                     style: const TextStyle(fontSize: 15, color: Colors.black87),
//                   ),
//                   const SizedBox(height: 20),

//                   /// Bouton WhatsApp
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['vendeurWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Le vendeur n'a pas renseigné de numéro WhatsApp")),
//                         );
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent(
//                         "Bonjour, je suis intéressé par le produit '$nom'.",
//                       );
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Impossible d’ouvrir WhatsApp")),
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.chat),
//                     label: const Text('Contacter via WhatsApp'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                     ),
//                   ),

//                   const SizedBox(height: 20),
//                   const Text(
//                     "Commentaires",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 8),

//                   /// Affichage commentaires
//                   StreamBuilder<QuerySnapshot>(
//                     stream: FirebaseFirestore.instance
//                         .collection('produits')
//                         .doc(produitId)
//                         .collection('commentaires')
//                         .orderBy('date', descending: true)
//                         .snapshots(),
//                     builder: (context, snapshot) {
//                       if (!snapshot.hasData) return const Text("Aucun commentaire");
//                       return Column(
//                         children: snapshot.data!.docs.map((doc) {
//                           final c = doc.data()! as Map<String, dynamic>;
//                           return ListTile(
//                             leading: const Icon(Icons.person, color: Colors.grey),
//                             title: Text(c['utilisateurNom'] ?? 'Anonyme'),
//                             subtitle: Text(c['texte'] ?? ''),
//                           );
//                         }).toList(),
//                       );
//                     },
//                   ),

//                   /// Ajout commentaire
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: commentaireController,
//                           decoration: InputDecoration(
//                             hintText: "Ajouter un commentaire...",
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.send, color: Colors.green),
//                         onPressed: () {
//                           if (commentaireController.text.trim().isNotEmpty) {
//                             FirebaseFirestore.instance
//                                 .collection('produits')
//                                 .doc(produitId)
//                                 .collection('commentaires')
//                                 .add({
//                               'utilisateurNom': 'Utilisateur',
//                               'texte': commentaireController.text.trim(),
//                               'date': FieldValue.serverTimestamp(),
//                             });
//                             commentaireController.clear();
//                           }
//                         },
//                       )
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),
//         body: Column(
//           children: [
//             /// Barre recherche + boutons
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Row(
//                 children: [
//                   /// Recherche
//                   Expanded(
//                     child: TextField(
//                       controller: _searchController,
//                       decoration: InputDecoration(
//                         hintText: 'Rechercher un produit...',
//                         prefixIcon: const Icon(Icons.search),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                       ),
//                       onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                     ),
//                   ),
//                   const SizedBox(width: 8),

//                   /// Ajouter produit
//                   ElevatedButton.icon(
//                     onPressed: () {
//                       Navigator.push(context, MaterialPageRoute(builder: (_) => AjouterProduitPage()));
//                     },
//                     icon: const Icon(Icons.add),
//                     label: const Text("Ajouter"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                     ),
//                   ),
//                   const SizedBox(width: 8),

//                   /// Voir Boutique
//                   ElevatedButton.icon(
//                     onPressed: () {
//                       Navigator.push(context, MaterialPageRoute(builder: (context) => BoutiquePage()));
//                     },
//                     icon: const Icon(Icons.store, color: Colors.white),
//                     label: const Text(
//                       "Voir Boutique",
//                       style: TextStyle(color: Colors.white, fontSize: 16),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             /// Liste produits
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(child: Text('Aucun produit disponible'));
//                   }

//                   return ListView.builder(
//                     itemCount: produits.length,
//                     itemBuilder: (context, index) {
//                       final p = produits[index].data()! as Map<String, dynamic>;
//                       return Card(
//                         margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         child: InkWell(
//                           onTap: () => _ouvrirDetailsProduit(
//                             context,
//                             produits[index].id,
//                             p,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               /// Info vendeur
//                               ListTile(
//                                 leading: CircleAvatar(
//                                   backgroundColor: Colors.green,
//                                   child: const Icon(Icons.person, color: Colors.white),
//                                 ),
//                                 title: Text(p['vendeurNom'] ?? 'Anonyme'),
//                                 subtitle: Text(p['categorie'] ?? 'Sans catégorie'),
//                               ),

//                               /// Image
//                               if (p['imageUrl'] != null && p['imageUrl'] != '')
//                                 ClipRRect(
//                                   borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                   child: buildProduitImage(p['imageUrl']),
//                                 ),

//                               /// Nom + prix + description
//                               Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       p['nom'] ?? '',
//                                       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//                                     ),
//                                     if (p['prix'] != null)
//                                       Text(
//                                         "${p['prix']} FCFA",
//                                         style: const TextStyle(color: Colors.green, fontSize: 14),
//                                       ),
//                                     const SizedBox(height: 6),
//                                     Text(
//                                       p['description'] ?? '',
//                                       style: const TextStyle(fontSize: 14, color: Colors.black87),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart'; 
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'loginPage.dart';
// import 'BoutiquePage.dart';
// import 'ajouterProduitPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';

//   /// Fonction pour afficher une image avec fallback
//   Widget buildProduitImage(String? imageUrl, {double height = 200}) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return Image.asset(
//         'assets/default_image.png',
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//       );
//     } else {
//       return Image.network(
//         imageUrl,
//         fit: BoxFit.cover,
//         width: double.infinity,
//         height: height,
//         loadingBuilder: (context, child, loadingProgress) {
//           if (loadingProgress == null) return child;
//           return Container(
//             height: height,
//             color: Colors.grey[200],
//             child: const Center(child: CircularProgressIndicator()),
//           );
//         },
//         errorBuilder: (context, error, stackTrace) {
//           return Image.asset(
//             'assets/images/bonwaz.png',
//             fit: BoxFit.cover,
//             width: double.infinity,
//             height: height,
//           );
//         },
//       );
//     }
//   }

//   // Ouvrir fiche produit
//   Future<void> _ouvrirDetailsProduit(BuildContext context, String produitId, Map<String, dynamic> produit) async {
//     final commentaireController = TextEditingController();

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.85,
//           maxChildSize: 0.95,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: EdgeInsets.only(
//                 left: 20,
//                 right: 20,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//                 top: 20,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: buildProduitImage(produit['imageUrl'], height: 220),
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     produit['nom'] ?? '',
//                     style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                   ),
//                   if (produit['prix'] != null)
//                     Text(
//                       "${produit['prix']} FCFA",
//                       style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600),
//                     ),
//                   const SizedBox(height: 6),
//                   if (produit['vendeurNom'] != null)
//                     Text(
//                       'Vendu par ${produit['vendeurNom']}',
//                       style: const TextStyle(fontSize: 14, color: Colors.grey),
//                     ),
//                   const SizedBox(height: 12),
//                   Text(
//                     produit['description'] ?? '',
//                     style: const TextStyle(fontSize: 15, color: Colors.black87),
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['vendeurWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Le vendeur n'a pas renseigné de numéro WhatsApp")),
//                         );
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent(
//                           "Bonjour, je suis intéressé par le produit '$nom'.");
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Impossible d’ouvrir WhatsApp")),
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.chat),
//                     label: const Text('Contacter via WhatsApp'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   const Text(
//                     "Commentaires",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 8),
//                   StreamBuilder<QuerySnapshot>(
//                     stream: FirebaseFirestore.instance
//                         .collection('produits')
//                         .doc(produitId)
//                         .collection('commentaires')
//                         .orderBy('date', descending: true)
//                         .snapshots(),
//                     builder: (context, snapshot) {
//                       if (!snapshot.hasData) return const Text("Aucun commentaire");
//                       return Column(
//                         children: snapshot.data!.docs.map((doc) {
//                           final c = doc.data()! as Map<String, dynamic>;
//                           return ListTile(
//                             leading: const Icon(Icons.person, color: Colors.grey),
//                             title: Text(c['utilisateurNom'] ?? 'Anonyme'),
//                             subtitle: Text(c['texte'] ?? ''),
//                           );
//                         }).toList(),
//                       );
//                     },
//                   ),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: commentaireController,
//                           decoration: InputDecoration(
//                             hintText: "Ajouter un commentaire...",
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.send, color: Colors.green),
//                         onPressed: () {
//                           if (commentaireController.text.trim().isNotEmpty) {
//                             FirebaseFirestore.instance
//                                 .collection('produits')
//                                 .doc(produitId)
//                                 .collection('commentaires')
//                                 .add({
//                               'utilisateurNom': 'Utilisateur',
//                               'texte': commentaireController.text.trim(),
//                               'date': FieldValue.serverTimestamp(),
//                             });
//                             commentaireController.clear();
//                           }
//                         },
//                       )
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),
//         body: Column(
//           children: [
//             // Barre de recherche + bouton ajouter
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _searchController,
//                       decoration: InputDecoration(
//                         hintText: 'Rechercher un produit...',
//                         prefixIcon: const Icon(Icons.search),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                       ),
//                       onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   ElevatedButton.icon(
//                     onPressed: () {
//                       Navigator.push(context, MaterialPageRoute(builder: (_) => AjouterProduitPage()));
//                     },
//                     icon: const Icon(Icons.add),
//                     label: const Text("Ajouter un produits"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green,
//                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                     ),
//                   ),
//                    const SizedBox(width: 8),
//                   ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                  backgroundColor: Colors.green, // Couleur du bouton
//                 padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 ),
//                 onPressed: () {
//                  Navigator.push(
//                   context,
//                    MaterialPageRoute(builder: (context) => BoutiquePage()), // ⬅️ remplace par ton vrai nom de classe
//                  );
//                 },
//                  icon: const Icon(Icons.store, color: Colors.white),
//                 label: const Text(
//                  "Voir la Boutique",
//                   style: TextStyle(color: Colors.white, fontSize: 16),
//                   ),
//                     // onPressed: () {
//                     //   Navigator.push(context, MaterialPageRoute(builder: (_) => AjouterProduitPage()));
//                     // },
//                     // icon: const Icon(Icons.add),
//                     // label: const Text("Ajouter un produits"),
//                     // style: ElevatedButton.styleFrom(
//                     //   backgroundColor: Colors.green,
//                     //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                     // ),
//                   ),

//                 ],
//               ),
//             ),

//             // Liste des publications
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     return _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(child: Text('Aucun produit disponible'));
//                   }

//                   return ListView.builder(
//                     itemCount: produits.length,
//                     itemBuilder: (context, index) {
//                       final p = produits[index].data()! as Map<String, dynamic>;
//                       return Card(
//                         margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             // Nom vendeur
//                             ListTile(
//                               leading: CircleAvatar(
//                                 backgroundColor: Colors.green,
//                                 child: const Icon(Icons.person, color: Colors.white),
//                               ),
//                               title: Text(p['vendeurNom'] ?? 'Anonyme'),
//                               subtitle: Text(p['categorie'] ?? 'Sans catégorie'),
//                             ),
//                             // Image
//                             if (p['imageUrl'] != null && p['imageUrl'] != '')
//                               ClipRRect(
//                                 borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                 child: buildProduitImage(p['imageUrl']),
//                               ),
//                             // Texte & prix
//                             Padding(
//                               padding: const EdgeInsets.all(12.0),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(p['nom'] ?? '',
//                                       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                                   if (p['prix'] != null)
//                                     Text("${p['prix']} FCFA",
//                                         style: const TextStyle(color: Colors.green, fontSize: 14)),
//                                   const SizedBox(height: 6),
//                                   Text(p['description'] ?? '',
//                                       style: const TextStyle(fontSize: 14, color: Colors.black87)),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// } 
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'loginPage.dart';
// import 'ajouterProduitPage.dart'; // Page d'ajout de produit

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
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

//   /// --- Ouvre la fiche détaillée d'un produit ---
//   Future<void> _ouvrirDetailsProduit(BuildContext context, String produitId, Map<String, dynamic> produit) async {
//     final commentaireController = TextEditingController();

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.85,
//           minChildSize: 0.5,
//           maxChildSize: 0.95,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: EdgeInsets.only(
//                 left: 20,
//                 right: 20,
//                 bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//                 top: 20,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // --- Image du produit ---
//                   if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: Image.network(
//                         produit['imageUrl'],
//                         height: 220,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   const SizedBox(height: 12),

//                   // --- Nom & prix ---
//                   Text(
//                     produit['nom'] ?? '',
//                     style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                   ),
//                   if (produit['prix'] != null)
//                     Text(
//                       "${produit['prix']} FCFA",
//                       style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600),
//                     ),
//                   const SizedBox(height: 6),

//                   // --- Vendeur ---
//                   if (produit['vendeurNom'] != null)
//                     Text(
//                       'Vendu par ${produit['vendeurNom']}',
//                       style: const TextStyle(fontSize: 14, color: Colors.grey),
//                     ),
//                   const SizedBox(height: 12),

//                   // --- Description ---
//                   Text(
//                     produit['description'] ?? '',
//                     style: const TextStyle(fontSize: 15, color: Colors.black87),
//                   ),
//                   const SizedBox(height: 20),

//                   // --- Bouton WhatsApp ---
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['vendeurWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Le vendeur n'a pas renseigné de numéro WhatsApp")),
//                         );
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent("Bonjour, je suis intéressé par le produit '$nom'.");
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Impossible d’ouvrir WhatsApp")),
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.chat),
//                     label: const Text('Contacter via WhatsApp'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   // --- Commentaires ---
//                   const Text(
//                     "Commentaires",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 8),

//                   StreamBuilder<QuerySnapshot>(
//                     stream: FirebaseFirestore.instance
//                         .collection('produits')
//                         .doc(produitId)
//                         .collection('commentaires')
//                         .orderBy('date', descending: true)
//                         .snapshots(),
//                     builder: (context, snapshot) {
//                       if (!snapshot.hasData) return const Text("Aucun commentaire");
//                       return Column(
//                         children: snapshot.data!.docs.map((doc) {
//                           final c = doc.data()! as Map<String, dynamic>;
//                           return ListTile(
//                             leading: const Icon(Icons.person, color: Colors.grey),
//                             title: Text(c['utilisateurNom'] ?? 'Anonyme'),
//                             subtitle: Text(c['texte'] ?? ''),
//                           );
//                         }).toList(),
//                       );
//                     },
//                   ),

//                   // --- Champ pour ajouter un commentaire ---
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextField(
//                           controller: commentaireController,
//                           decoration: InputDecoration(
//                             hintText: "Ajouter un commentaire...",
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                           ),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.send, color: Colors.green),
//                         onPressed: () {
//                           if (commentaireController.text.trim().isNotEmpty) {
//                             FirebaseFirestore.instance
//                                 .collection('produits')
//                                 .doc(produitId)
//                                 .collection('commentaires')
//                                 .add({
//                               'utilisateurNom': 'Utilisateur', // 🔹 à remplacer par le nom réel
//                               'texte': commentaireController.text.trim(),
//                               'date': FieldValue.serverTimestamp(),
//                             });
//                             commentaireController.clear();
//                           }
//                         },
//                       )
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),

//         // --- Bouton flottant pour ajouter un produit ---
//         floatingActionButton: FloatingActionButton.extended(
//           backgroundColor: Colors.green[700],
//           icon: const Icon(Icons.add),
//           label: const Text("Ajouter"),
//           onPressed: () {
//             Navigator.push(context, MaterialPageRoute(builder: (context) => AjouterProduitPage()));
//           },
//         ),

//         body: Column(
//           children: [
//             // --- Barre de recherche ---
//             Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       hintText: 'Rechercher un produit...',
//                       prefixIcon: const Icon(Icons.search),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                     ),
//                     onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                   ),
//                   const SizedBox(height: 10),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: _categories.map((cat) {
//                         final isSelected = _selectedCategory == cat;
//                         return Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 6.0),
//                           child: ChoiceChip(
//                             label: Text(cat),
//                             selected: isSelected,
//                             onSelected: (_) => setState(() => _selectedCategory = cat),
//                             selectedColor: Colors.green[700],
//                             backgroundColor: Colors.grey[200],
//                             labelStyle: TextStyle(
//                               color: isSelected ? Colors.white : Colors.black,
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // --- Liste des produits ---
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     final categorie = (data['categorie'] ?? 'Autres');
//                     final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                     final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;
//                     return matchSearch && matchCategorie;
//                   }).toList();

//                   if (produits.isEmpty) {
//                     return const Center(child: Text('Aucun produit disponible'));
//                   }

//                   return SingleChildScrollView(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 8),
//                       child: Wrap(
//                         spacing: 8,
//                         runSpacing: 8,
//                         children: produits.map((doc) {
//                           final p = doc.data()! as Map<String, dynamic>;
//                           return GestureDetector(
//                             onTap: () => _ouvrirDetailsProduit(context, doc.id, p),
//                             child: Container(
//                               width: MediaQuery.of(context).size.width / 2 - 12,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12),
//                                 boxShadow: [
//                                   BoxShadow(color: Colors.grey.shade300, blurRadius: 4, offset: const Offset(2, 2)),
//                                 ],
//                               ),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
//                                     child: p['imageUrl'] != null && p['imageUrl'] != ''
//                                         ? Image.network(
//                                             p['imageUrl'],
//                                             fit: BoxFit.cover,
//                                             height: 130,
//                                             width: double.infinity,
//                                           )
//                                         : Container(
//                                             height: 130,
//                                             color: Colors.grey[300],
//                                             child: const Icon(Icons.shopping_bag, size: 60, color: Colors.grey),
//                                           ),
//                                   ),
//                                   Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           p['nom'] ?? '',
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                                         ),
//                                         if (p['prix'] != null)
//                                           Text("${p['prix']} FCFA",
//                                               style: const TextStyle(fontSize: 13, color: Colors.green)),
//                                         if (p['vendeurNom'] != null)
//                                           Text(
//                                             p['vendeurNom'],
//                                             style: const TextStyle(fontSize: 12, color: Colors.grey),
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'loginPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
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

//   // --- Fonction d'affichage des détails d'un produit ---
//   Future<void> _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.65,
//           minChildSize: 0.5,
//           maxChildSize: 0.90,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: Image.network(
//                         produit['imageUrl'],
//                         height: 200,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   const SizedBox(height: 16),
//                   Text(
//                     produit['nom'] ?? '',
//                     style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 6),
//                   if (produit['prix'] != null)
//                     Text(
//                       "${produit['prix']} FCFA",
//                       style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.w600),
//                     ),
//                   const SizedBox(height: 6),
//                   if (produit['vendeurNom'] != null)
//                     Text(
//                       'Vendu par ${produit['vendeurNom']}',
//                       style: const TextStyle(fontSize: 14, color: Colors.grey),
//                     ),
//                   const SizedBox(height: 12),
//                   Text(
//                     produit['description'] ?? '',
//                     style: const TextStyle(fontSize: 16, color: Colors.black87),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['vendeurWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Le vendeur n'a pas renseigné de numéro WhatsApp")),
//                         );
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent("Bonjour, je suis intéressé par le produit '$nom'.");
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Impossible d’ouvrir WhatsApp")),
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.chat),
//                     label: const Text('Contacter via WhatsApp'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
//                     ),
//                   )
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => LoginPage()),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),
//         body: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       hintText: 'Rechercher un produit...',
//                       prefixIcon: const Icon(Icons.search),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                     ),
//                     onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                   ),
//                   const SizedBox(height: 10),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: _categories.map((cat) {
//                         final isSelected = _selectedCategory == cat;
//                         return Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 6.0),
//                           child: ChoiceChip(
//                             label: Text(cat),
//                             selected: isSelected,
//                             onSelected: (_) => setState(() => _selectedCategory = cat),
//                             selectedColor: Colors.green[700],
//                             backgroundColor: Colors.grey[200],
//                             labelStyle: TextStyle(
//                               color: isSelected ? Colors.white : Colors.black,
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .orderBy('dateAjout', descending: true) // produits récents en premier
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                     return const Center(
//                       child: Text(
//                         'Aucun produit disponible pour le moment',
//                         style: TextStyle(fontSize: 16, color: Colors.grey),
//                       ),
//                     );
//                   }

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     final categorie = (data['categorie'] ?? 'Autres');

//                     final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                     final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;

//                     return matchSearch && matchCategorie;
//                   }).toList();

//                   return SingleChildScrollView(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       child: Wrap(
//                         spacing: 12,
//                         runSpacing: 12,
//                         children: produits.map((doc) {
//                           final p = doc.data()! as Map<String, dynamic>;
//                           return GestureDetector(
//                             onTap: () => _ouvrirDetailsProduit(context, p),
//                             child: Container(
//                               width: MediaQuery.of(context).size.width / 2 - 24,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(16),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.grey.shade300,
//                                     blurRadius: 4,
//                                     offset: const Offset(2, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: Column(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//                                     child: p['imageUrl'] != null && p['imageUrl'] != ''
//                                         ? Image.network(
//                                             p['imageUrl'],
//                                             fit: BoxFit.cover,
//                                             height: 130,
//                                             width: double.infinity,
//                                           )
//                                         : Container(
//                                             height: 130,
//                                             color: Colors.grey[300],
//                                             child: const Icon(Icons.shopping_bag, size: 60, color: Colors.grey),
//                                           ),
//                                   ),
//                                   Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Column(
//                                       children: [
//                                         Text(
//                                           p['nom'] ?? '',
//                                           textAlign: TextAlign.center,
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.w600,
//                                             fontSize: 14,
//                                           ),
//                                         ),
//                                         if (p['prix'] != null)
//                                           Text(
//                                             "${p['prix']} FCFA",
//                                             style: const TextStyle(fontSize: 13, color: Colors.green),
//                                           ),
//                                         if (p['vendeurNom'] != null)
//                                           Text(
//                                             p['vendeurNom'],
//                                             style: const TextStyle(fontSize: 12, color: Colors.grey),
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'loginPage.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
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

//   Future<void> _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.6,
//           minChildSize: 0.5,
//           maxChildSize: 0.90,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: Image.network(
//                         produit['imageUrl'],
//                         height: 200,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   const SizedBox(height: 16),
//                   Text(
//                     produit['nom'] ?? '',
//                     style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 8),
//                   if (produit['vendeurNom'] != null)
//                     Text(
//                       'Vendu par ${produit['vendeurNom']}',
//                       style: const TextStyle(fontSize: 14, color: Colors.grey),
//                     ),
//                   const SizedBox(height: 18),
//                   Text(
//                     produit['description'] ?? '',
//                     style: const TextStyle(fontSize: 16, color: Colors.black87),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['vendeurWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Le vendeur n'a pas renseigné de numéro WhatsApp")),
//                         );
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent("Bonjour, je suis intéressé par le produit '$nom'.");
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Impossible d’ouvrir WhatsApp")),
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.chat),
//                     label: const Text('Contacter via WhatsApp'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
//                     ),
//                   )
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => LoginPage()),
//         );
//         return false; // Empêche la fermeture directe
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey[100],
//         appBar: AppBar(
//           title: const Text('Marketplace'),
//           backgroundColor: Colors.green[700],
//           centerTitle: true,
//         ),
//         body: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(12.0),
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: _searchController,
//                     decoration: InputDecoration(
//                       hintText: 'Rechercher un produit...',
//                       prefixIcon: const Icon(Icons.search),
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                     ),
//                     onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
//                   ),
//                   const SizedBox(height: 10),
//                   SingleChildScrollView(
//                     scrollDirection: Axis.horizontal,
//                     child: Row(
//                       children: _categories.map((cat) {
//                         final isSelected = _selectedCategory == cat;
//                         return Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 6.0),
//                           child: ChoiceChip(
//                             label: Text(cat),
//                             selected: isSelected,
//                             onSelected: (_) => setState(() => _selectedCategory = cat),
//                             selectedColor: Colors.green[700],
//                             backgroundColor: Colors.grey[200],
//                             labelStyle: TextStyle(
//                               color: isSelected ? Colors.white : Colors.black,
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance.collection('produits').snapshots(),
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                     return const Center(
//                       child: Text(
//                         'Aucun produit disponible pour le moment',
//                         style: TextStyle(fontSize: 16, color: Colors.grey),
//                       ),
//                     );
//                   }

//                   final produits = snapshot.data!.docs.where((doc) {
//                     final data = doc.data()! as Map<String, dynamic>;
//                     final nom = (data['nom'] ?? '').toString().toLowerCase();
//                     final categorie = (data['categorie'] ?? 'Autre');

//                     final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                     final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;

//                     return matchSearch && matchCategorie;
//                   }).toList();

//                   return SingleChildScrollView(
//                     child: Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 12),
//                       child: Wrap(
//                         spacing: 12,
//                         runSpacing: 12,
//                         children: produits.map((doc) {
//                           final p = doc.data()! as Map<String, dynamic>;
//                           return GestureDetector(
//                             onTap: () => _ouvrirDetailsProduit(context, p),
//                             child: Container(
//                               width: MediaQuery.of(context).size.width / 2 - 24,
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(16),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.grey.shade300,
//                                     blurRadius: 4,
//                                     offset: const Offset(2, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: Column(
//                                 children: [
//                                   ClipRRect(
//                                     borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//                                     child: p['imageUrl'] != null && p['imageUrl'] != ''
//                                         ? Image.network(
//                                             p['imageUrl'],
//                                             fit: BoxFit.cover,
//                                             height: 130,
//                                             width: double.infinity,
//                                           )
//                                         : Container(
//                                             height: 130,
//                                             color: Colors.grey[300],
//                                             child: const Icon(Icons.shopping_bag, size: 60, color: Colors.grey),
//                                           ),
//                                   ),
//                                   Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Column(
//                                       children: [
//                                         Text(
//                                           p['nom'] ?? '',
//                                           textAlign: TextAlign.center,
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.w600,
//                                             fontSize: 14,
//                                             color: Colors.black87,
//                                           ),
//                                         ),
//                                         if (p['vendeurNom'] != null)
//                                           Text(
//                                             p['vendeurNom'],
//                                             style: const TextStyle(fontSize: 12, color: Colors.grey),
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ),
//                   );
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
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedCategory = 'Toutes catégories';

//   // Catégories adaptées pour un marché généraliste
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

//   // Ouvrir le détail d’un produit
//   Future<void> _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.6,
//           minChildSize: 0.5,
//           maxChildSize: 0.90,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: Image.network(
//                         produit['imageUrl'],
//                         height: 200,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   const SizedBox(height: 16),
//                   Text(
//                     produit['nom'] ?? '',
//                     style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 8),
//                   if (produit['vendeurNom'] != null)
//                     Text(
//                       'Vendu par ${produit['vendeurNom']}',
//                       style: const TextStyle(fontSize: 14, color: Colors.grey),
//                     ),
//                   const SizedBox(height: 18),
//                   Text(
//                     produit['description'] ?? '',
//                     style: const TextStyle(fontSize: 16, color: Colors.black87),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['vendeurWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Le vendeur n'a pas renseigné de numéro WhatsApp")),
//                         );
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent("Bonjour, je suis intéressé par le produit '$nom'.");
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(content: Text("Impossible d’ouvrir WhatsApp")),
//                         );
//                       }
//                     },
//                     icon: const Icon(Icons.chat),
//                     label: const Text('Contacter via WhatsApp'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
//                     ),
//                   )
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   // Construction de l'UI
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text('Marketplace'),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
//       ),
//       body: Column(
//         children: [
//           // Barre de recherche + catégories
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

//           // Liste des produits
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance.collection('produits').snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(
//                     child: Text(
//                       'Aucun produit disponible pour le moment',
//                       style: TextStyle(fontSize: 16, color: Colors.grey),
//                     ),
//                   );
//                 }

//                 final produits = snapshot.data!.docs.where((doc) {
//                   final data = doc.data()! as Map<String, dynamic>;
//                   final nom = (data['nom'] ?? '').toString().toLowerCase();
//                   final categorie = (data['categorie'] ?? 'Autre');

//                   final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   final matchCategorie = _selectedCategory == 'Toutes catégories' || categorie == _selectedCategory;

//                   return matchSearch && matchCategorie;
//                 }).toList();

//                 return SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Wrap(
//                       spacing: 12,
//                       runSpacing: 12,
//                       children: produits.map((doc) {
//                         final p = doc.data()! as Map<String, dynamic>;
//                         return GestureDetector(
//                           onTap: () => _ouvrirDetailsProduit(context, p),
//                           child: Container(
//                             width: MediaQuery.of(context).size.width / 2 - 24,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(16),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.shade300,
//                                   blurRadius: 4,
//                                   offset: const Offset(2, 2),
//                                 ),
//                               ],
//                             ),
//                             child: Column(
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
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
//                                     children: [
//                                       Text(
//                                         p['nom'] ?? '',
//                                         textAlign: TextAlign.center,
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: 14,
//                                           color: Colors.black87,
//                                         ),
//                                       ),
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
// import 'package:easy_localization/easy_localization.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   final TextEditingController _searchController = TextEditingController();
//   String _searchQuery = '';
//   String _selectedCategory = 'Toutes';

//   final List<String> _categories = [
//     'Toutes',
//     'Crème',
//     'Lotion',
//     'Sirop',
//     'Complément',
//     'Hygiène',
//     'Médicament'
//   ];

//   String _translateCategory(String cat) {
//     switch (cat) {
//       case 'Toutes':
//         return 'all'.tr();
//       case 'Crème':
//         return 'cream'.tr();
//       case 'Lotion':
//         return 'lotion'.tr();
//       case 'Sirop':
//         return 'syrup'.tr();
//       case 'Complément':
//         return 'supplement'.tr();
//       case 'Hygiène':
//         return 'hygiene'.tr();
//       case 'Médicament':
//         return 'medicine'.tr();
//       default:
//         return cat;
//     }
//   }

//   Future<void> _ouvrirDetailsProduit(BuildContext context, Map<String, dynamic> produit) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
//       builder: (_) {
//         return DraggableScrollableSheet(
//           expand: false,
//           initialChildSize: 0.6,
//           minChildSize: 0.5,
//           maxChildSize: 0.90,
//           builder: (_, scrollController) {
//             return SingleChildScrollView(
//               controller: scrollController,
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   if ((produit['imageUrl'] ?? '').toString().isNotEmpty)
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(16),
//                       child: Image.network(
//                         produit['imageUrl'],
//                         height: 160,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                     ),
//                   const SizedBox(height: 16),
//                   Text(
//                     produit['nom'] ?? '',
//                     style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green[800]),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 8),
//                   if (produit['pharmacieNom'] != null)
//                     Text(
//                       'Par ${produit['pharmacieNom']}',
//                       style: TextStyle(fontSize: 14, color: Colors.grey[600]),
//                     ),
//                   const SizedBox(height: 18),
//                   Text(
//                     produit['description'] ?? '',
//                     style: TextStyle(fontSize: 18, color: Color.fromARGB(255, 24, 23, 23)),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () async {
//                       final numero = produit['pharmacieWhatsApp'] ?? '';
//                       if (numero.isEmpty) {
//                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("whatsapp_not_defined".tr())));
//                         return;
//                       }
//                       final nom = produit['nom'] ?? 'un produit';
//                       final message = Uri.encodeComponent("Bonjour, je suis intéressé par le produit '$nom'.");
//                       final url = 'https://wa.me/$numero?text=$message';

//                       if (await canLaunchUrl(Uri.parse(url))) {
//                         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("open_whatsapp_error".tr())));
//                       }
//                     },
//                     icon: Icon(Icons.chat),
//                     label: Text('order_via_whatsapp'.tr()),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green.shade700,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//                       padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
//                     ),
//                   )
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: Text('boutique_title'.tr()),
//         backgroundColor: Colors.green[700],
//         centerTitle: true,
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
//                     hintText: 'search_product_hint'.tr(),
//                     prefixIcon: Icon(Icons.search),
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
//                           label: Text(_translateCategory(cat)),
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
//               stream: FirebaseFirestore.instance.collection('boutique').snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting)
//                   return Center(child: CircularProgressIndicator());

//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
//                   return Center(child: Text('no_products'.tr(), style: TextStyle(fontSize: 18)));

//                 final produits = snapshot.data!.docs.where((doc) {
//                   final data = doc.data()! as Map<String, dynamic>;
//                   final nom = (data['nom'] ?? '').toString().toLowerCase();
//                   final categorie = (data['categorie'] ?? 'Autre');

//                   final matchSearch = _searchQuery.isEmpty || nom.contains(_searchQuery);
//                   final matchCategorie = _selectedCategory == 'Toutes' || categorie == _selectedCategory;

//                   return matchSearch && matchCategorie;
//                 }).toList();

//                 return SingleChildScrollView(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: Wrap(
//                       spacing: 12,
//                       runSpacing: 12,
//                       children: produits.map((doc) {
//                         final p = doc.data()! as Map<String, dynamic>;
//                         return GestureDetector(
//                           onTap: () => _ouvrirDetailsProduit(context, p),
//                           child: Container(
//                             width: MediaQuery.of(context).size.width / 2 - 24,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(16),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.shade300,
//                                   blurRadius: 4,
//                                   offset: Offset(2, 2),
//                                 ),
//                               ],
//                             ),
//                             child: Column(
//                               children: [
//                                 ClipRRect(
//                                   borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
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
//                                           child: Icon(Icons.medical_services, size: 60, color: Colors.grey[600]),
//                                         ),
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: Column(
//                                     children: [
//                                       Text(
//                                         p['nom'] ?? '',
//                                         textAlign: TextAlign.center,
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: 14,
//                                           color: Colors.green[900],
//                                         ),
//                                       ),
//                                       if (p['pharmacieNom'] != null)
//                                         Text(
//                                           p['pharmacieNom'],
//                                           style: TextStyle(fontSize: 12, color: Colors.grey[600]),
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
// import 'add_annonce_page.dart';
// import 'annonce_detail_page.dart';
// import 'mon_profil_page.dart';

// class MarketplacePage extends StatefulWidget {
//   @override
//   _MarketplacePageState createState() => _MarketplacePageState();
// }

// class _MarketplacePageState extends State<MarketplacePage> {
//   int _selectedIndex = 0;

//   final List<Widget> _pages = [
//     MarketplaceList(),
//     AddAnnoncePage(),
//     MonProfilPage(),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _pages[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _selectedIndex,
//         selectedItemColor: Colors.green,
//         onTap: (index) => setState(() => _selectedIndex = index),
//         items: [
//           BottomNavigationBarItem(icon: Icon(Icons.store), label: "Annonces"),
//           BottomNavigationBarItem(icon: Icon(Icons.add_box), label: "Publier"),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profil"),
//         ],
//       ),
//     );
//   }
// }

// class MarketplaceList extends StatelessWidget {
//   void _openWhatsApp(String phone) async {
//     final Uri url = Uri.parse("https://wa.me/$phone");
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.externalApplication);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Bon Waz a Diler"),
//         backgroundColor: Colors.green,
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('annonces')
//             .orderBy('date', descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return Center(child: CircularProgressIndicator());
//           }

//           var annonces = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: annonces.length,
//             itemBuilder: (context, index) {
//               var annonce = annonces[index];
//               return Card(
//                 margin: EdgeInsets.all(8),
//                 child: ListTile(
//                   leading: Image.network(
//                     annonce['photoUrl'],
//                     width: 70,
//                     fit: BoxFit.cover,
//                   ),
//                   title: Text("${annonce['titre']} - ${annonce['prix']} FCFA"),
//                   subtitle: Text(annonce['ville']),
//                   trailing: IconButton(
//                     icon: Icon(Icons.whatsapp, color: Colors.green),
//                     onPressed: () => _openWhatsApp(annonce['whatsapp']),
//                   ),
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => AnnonceDetailPage(annonce: annonce),
//                       ),
//                     );
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
