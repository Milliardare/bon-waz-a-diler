import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'VipOptionsPage.dart';


class AjouterProduitPage extends StatefulWidget {
  @override
  _AjouterProduitPageState createState() => _AjouterProduitPageState();
}

class _AjouterProduitPageState extends State<AjouterProduitPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  String _categorie = 'Toutes catégories';
  List<File> _imagesFiles = [];
  List<Uint8List> _webImages = [];
  bool _loading = false;

  String? photoProfilVendeur;
  final String cloudName = "dn2hrc8d5";
  final String uploadPreset = "marketplace_preset";

  final List<String> _categories = [
    'Toutes catégories','Électronique','Mode & Vêtements','Chaussures','Accessoires','Beauté & Soins',
    'Maison & Décoration','Meubles','Immobiliers','Alimentation & Boissons','Produits frais','Animaux',
    'Jouets & Jeux','Sports & Loisirs','Outils & Bricolage','Automobile & Moto','Téléphonie & Tablettes',
    'Informatique & Gadgets','Livres & Médias','Bébés & Enfants','Santé & Bien-être','Art & Artisanat',
    'Musique & Instruments','Vélos & Trottinettes','Vêtements d\'extérieur','Produits écologiques',
    'Services & Prestations','Autres',
  ];

  @override
  void initState() {
    super.initState();
    _loadPhotoProfilVendeur();
  }

  Future<void> _loadPhotoProfilVendeur() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();
      setState(() {
        photoProfilVendeur = doc['photo'] ?? '';
      });
    }
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final pickedFiles = await picker.pickMultiImage(imageQuality: 80);
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      final limitedFiles = pickedFiles.take(5).toList();
      if (kIsWeb) {
        final imagesData = await Future.wait(limitedFiles.map((file) => file.readAsBytes()));
        setState(() => _webImages = imagesData);
      } else {
        setState(() => _imagesFiles = limitedFiles.map((x) => File(x.path)).toList());
      }
    }
  }

  Future<List<String>?> _uploadImagesToCloudinary() async {
    List<String> urls = [];
    try {
      if (kIsWeb) {
        for (var imgBytes in _webImages) {
          final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
          var request = http.MultipartRequest('POST', uri);
          request.fields['upload_preset'] = uploadPreset;
          request.files.add(http.MultipartFile.fromBytes('file', imgBytes, filename: 'upload.jpg'));
          var response = await request.send();
          if (response.statusCode == 200) {
            var responseData = await response.stream.bytesToString();
            var jsonData = json.decode(responseData);
            urls.add(jsonData['secure_url']);
          } else return null;
        }
      } else {
        for (var file in _imagesFiles) {
          final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
          var request = http.MultipartRequest('POST', uri);
          request.fields['upload_preset'] = uploadPreset;
          request.files.add(await http.MultipartFile.fromPath('file', file.path));
          var response = await request.send();
          if (response.statusCode == 200) {
            var responseData = await response.stream.bytesToString();
            var jsonData = json.decode(responseData);
            urls.add(jsonData['secure_url']);
          } else return null;
        }
      }
      return urls;
    } catch (e) {
      print("Erreur upload Cloudinary: $e");
      return null;
    }
  }

  Future<void> _ajouterProduit() async {
    if (!_formKey.currentState!.validate() || (kIsWeb ? _webImages.isEmpty : _imagesFiles.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs et choisir au moins une image")),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final vendeur = FirebaseAuth.instance.currentUser;
      if (vendeur == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vous devez être connecté")),
        );
        setState(() => _loading = false);
        return;
      }

      List<String>? imageUrls = await _uploadImagesToCloudinary();
      if (imageUrls == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Erreur lors de l'upload des images")),
        );
        setState(() => _loading = false);
        return;
      }

      DocumentSnapshot vendeurDoc = await FirebaseFirestore.instance.collection('utilisateurs').doc(vendeur.uid).get();
       String vendeurNom = vendeurDoc['nom'] ?? vendeur.displayName ?? 'Vendeur';
      String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';
      String photoVendeur = vendeurDoc['photo'] ?? vendeur.photoURL ?? '';
      // String vendeurNom = vendeurDoc['nom'] ?? 'Vendeur inconnu';
      // String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';

      await FirebaseFirestore.instance.collection('produits').add({
        'nom': _nomController.text.trim(),
        'description': _descriptionController.text.trim(),
        'prix': double.tryParse(_prixController.text) ?? 0,
        'categorie': _categorie,
        'imagesUrls': imageUrls,
        'vendeurId': vendeur.uid,
        'vendeurNom': vendeurNom,
        'vendeurWhatsApp': vendeurWhatsApp,
        'photoUrl': photoVendeur,
        // 'photoUrl': photoProfilVendeur ?? '',
        'likes': 0,
        'likedBy': [],
        'dateAjout': FieldValue.serverTimestamp(),
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Produit ajouté avec succès ✅")),
      );
    } catch (e) {
      print("Erreur ajout produit: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ajouter un produit"),
        backgroundColor: Colors.green[700],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Zone images
                        GestureDetector(
                          onTap: _pickImages,
                          child: Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: (kIsWeb ? _webImages.isNotEmpty : _imagesFiles.isNotEmpty)
                                ? ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: kIsWeb ? _webImages.length : _imagesFiles.length,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: kIsWeb
                                            ? Image.memory(_webImages[index], width: 120, fit: BoxFit.cover)
                                            : Image.file(_imagesFiles[index], width: 120, fit: BoxFit.cover),
                                      );
                                    },
                                  )
                                : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Nom du produit
                        TextFormField(
                          controller: _nomController,
                          decoration: InputDecoration(
                            labelText: "Nom du produit",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          validator: (v) => v!.isEmpty ? "Nom requis" : null,
                        ),
                        const SizedBox(height: 12),

                        // Description
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: "Description et lieu/ville",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          validator: (v) => v!.isEmpty ? "Description requise" : null,
                        ),
                        const SizedBox(height: 12),

                        // Prix
                        TextFormField(
                          controller: _prixController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: "Prix sans (FCFA)",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                          validator: (v) => v!.isEmpty ? "Prix requis" : null,
                        ),
                        const SizedBox(height: 12),

                        // Catégorie
                        DropdownButtonFormField<String>(
                          value: _categorie,
                          items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                          onChanged: (val) => setState(() => _categorie = val!),
                          decoration: InputDecoration(
                            labelText: "Catégorie",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey[100],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Bouton ajouter
                        ElevatedButton.icon(
                          onPressed: _ajouterProduit,
                          icon: const Icon(Icons.add),
                          label: const Text("Ajouter"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                           ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => VipOptionsPage(categorie: _categorie),
                              ),
                            );
                          },
                          icon: const Icon(Icons.star, color: Colors.black),
                          label: const Text(
                            "Privilège / VIP",
                            style: TextStyle(color: Color.fromARGB(255, 0, 0, 0), fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber, // bouton doré
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}


// import 'dart:io' show File;
// import 'dart:typed_data';
// import 'package:flutter/foundation.dart'; // kIsWeb
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class AjouterProduitPage extends StatefulWidget {
//   @override
//   _AjouterProduitPageState createState() => _AjouterProduitPageState();
// }

// class _AjouterProduitPageState extends State<AjouterProduitPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nomController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _prixController = TextEditingController();
//   String _categorie = 'Toutes catégories';
//   List<File> _imagesFiles = [];
//   List<Uint8List> _webImages = [];
//   bool _loading = false;

//   String? photoProfilVendeur; // <-- Ajout de la variable ici

//   /// 🔹 Infos Cloudinary
//   final String cloudName = "dn2hrc8d5";
//   final String uploadPreset = "marketplace_preset";

//   final List<String> _categories = [
//     'Toutes catégories',
//   'Électronique',
//   'Mode & Vêtements',
//   'Chaussures',
//   'Accessoires',
//   'Beauté & Soins',
//   'Maison & Décoration',
//   'Meubles',
//   'Immobiliers',  // majuscule pour la cohérence + virgule ajoutée
//   'Alimentation & Boissons',
//   'Produits frais',
//   'Animaux',
//   'Jouets & Jeux',
//   'Sports & Loisirs',
//   'Outils & Bricolage',
//   'Automobile & Moto',
//   'Téléphonie & Tablettes',
//   'Informatique & Gadgets',
//   'Livres & Médias',
//   'Bébés & Enfants',
//   'Santé & Bien-être',
//   'Art & Artisanat',
//   'Musique & Instruments',
//   'Vélos & Trottinettes',
//   'Vêtements d\'extérieur',
//   'Produits écologiques',
//   'Services & Prestations',
//   'Autres',
//     // 'Toutes catégories',
//     // 'Électronique',
//     // 'Mode & Vêtements',
//     // 'Chaussures',
//     // 'Accessoires',
//     // 'Beauté & Soins',
//     // 'Maison & Décoration',
//     // 'Meubles',
//     // 'immobiliers'
//     // 'Alimentation & Boissons',
//     // 'Produits frais',
//     // 'Animaux',
//     // 'Jouets & Jeux',
//     // 'Sports & Loisirs',
//     // 'Outils & Bricolage',
//     // 'Automobile & Moto',
//     // 'Autres'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadPhotoProfilVendeur();
//   }

//   Future<void> _loadPhotoProfilVendeur() async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user != null) {
//       final doc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();
//       setState(() {
//         photoProfilVendeur = doc['photo'] ?? '';
//       });
//     }
//   }

//   /// Sélection multiple d'images (max 5)
//   Future<void> _pickImages() async {
//     final picker = ImagePicker();
//     final pickedFiles = await picker.pickMultiImage(imageQuality: 80);

//     if (pickedFiles != null && pickedFiles.isNotEmpty) {
//       final limitedFiles = pickedFiles.take(5).toList(); // max 5

//       if (kIsWeb) {
//         // Web => lire en mémoire (Uint8List)
//         final imagesData = await Future.wait(
//           limitedFiles.map((file) => file.readAsBytes()),
//         );
//         setState(() {
//           _webImages = imagesData;
//         });
//       } else {
//         // Mobile => utiliser File
//         setState(() {
//           _imagesFiles = limitedFiles.map((x) => File(x.path)).toList();
//         });
//       }
//     }
//   }

//   /// Upload toutes les images vers Cloudinary
//   Future<List<String>?> _uploadImagesToCloudinary() async {
//     List<String> urls = [];
//     try {
//       if (kIsWeb) {
//         for (var imgBytes in _webImages) {
//           final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
//           var request = http.MultipartRequest('POST', uri);
//           request.fields['upload_preset'] = uploadPreset;
//           request.files.add(http.MultipartFile.fromBytes('file', imgBytes, filename: 'upload.jpg'));

//           var response = await request.send();
//           if (response.statusCode == 200) {
//             var responseData = await response.stream.bytesToString();
//             var jsonData = json.decode(responseData);
//             urls.add(jsonData['secure_url']);
//           } else {
//             print("Erreur Cloudinary: ${response.statusCode}");
//             return null;
//           }
//         }
//       } else {
//         for (var file in _imagesFiles) {
//           final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
//           var request = http.MultipartRequest('POST', uri);
//           request.fields['upload_preset'] = uploadPreset;
//           request.files.add(await http.MultipartFile.fromPath('file', file.path));

//           var response = await request.send();
//           if (response.statusCode == 200) {
//             var responseData = await response.stream.bytesToString();
//             var jsonData = json.decode(responseData);
//             urls.add(jsonData['secure_url']);
//           } else {
//             print("Erreur Cloudinary: ${response.statusCode}");
//             return null;
//           }
//         }
//       }
//       return urls;
//     } catch (e) {
//       print("Erreur upload Cloudinary: $e");
//       return null;
//     }
//   }

//   /// Ajout du produit
//   Future<void> _ajouterProduit() async {
//     if (!_formKey.currentState!.validate() ||
//         (kIsWeb ? _webImages.isEmpty : _imagesFiles.isEmpty)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez remplir tous les champs et choisir au moins une image")),
//       );
//       return;
//     }

//     setState(() => _loading = true);

//     try {
//       final vendeur = FirebaseAuth.instance.currentUser;
//       if (vendeur == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Vous devez être connecté")),
//         );
//         setState(() => _loading = false);
//         return;
//       }

//       /// Upload images
//       List<String>? imageUrls = await _uploadImagesToCloudinary();
//       if (imageUrls == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Erreur lors de l'upload des images")),
//         );
//         setState(() => _loading = false);
//         return;
//       }

//       /// Infos vendeur
//       DocumentSnapshot vendeurDoc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(vendeur.uid)
//           .get();

//       String vendeurNom = vendeurDoc['nom'] ?? 'Vendeur inconnu';
//       String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';

//       /// Sauvegarde Firestore
//       await FirebaseFirestore.instance.collection('produits').add({
//         'nom': _nomController.text.trim(),
//         'description': _descriptionController.text.trim(),
//         'prix': double.tryParse(_prixController.text) ?? 0,
//         'categorie': _categorie,
//         'imagesUrls': imageUrls, // Liste d'images
//         'vendeurId': vendeur.uid,
//         'vendeurNom': vendeurNom,
//         'vendeurWhatsApp': vendeurWhatsApp,
//         'photoUrl': photoProfilVendeur ?? '', // <-- ici on utilise la variable récupérée

//           // 🔹 Ajout des champs Like
//         'likes': 0,
//         'likedBy': [],

//         'dateAjout': FieldValue.serverTimestamp(),
//       });

//       Navigator.pop(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Produit ajouté avec succès ✅")),
//       );
//     } catch (e) {
//       print("Erreur ajout produit: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Erreur: $e")),
//       );
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Ajouter un produit"),
//         backgroundColor: Colors.green[700],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16),
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       GestureDetector(
//                         onTap: _pickImages,
//                         child: Container(
//                           height: 150,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.grey[200],
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: (kIsWeb ? _webImages.isNotEmpty : _imagesFiles.isNotEmpty)
//                               ? ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: kIsWeb ? _webImages.length : _imagesFiles.length,
//                                   itemBuilder: (context, index) {
//                                     return Padding(
//                                       padding: const EdgeInsets.all(4.0),
//                                       child: kIsWeb
//                                           ? Image.memory(_webImages[index], width: 120, fit: BoxFit.cover)
//                                           : Image.file(_imagesFiles[index], width: 120, fit: BoxFit.cover),
//                                     );
//                                   },
//                                 )
//                               : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _nomController,
//                         decoration: const InputDecoration(labelText: "Nom du produit"),
//                         validator: (v) => v!.isEmpty ? "Nom requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _descriptionController,
//                         decoration: const InputDecoration(labelText: "Description et lieu/ville"),
//                         maxLines: 3,
//                         validator: (v) => v!.isEmpty ? "Description requise" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _prixController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: "Prix sans (FCFA)"),
//                         validator: (v) => v!.isEmpty ? "Prix requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         value: _categorie,
//                         items: _categories.map((cat) {
//                           return DropdownMenuItem(value: cat, child: Text(cat));
//                         }).toList(),
//                         onChanged: (val) => setState(() => _categorie = val!),
//                         decoration: const InputDecoration(labelText: "Catégorie"),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton.icon(
//                         onPressed: _ajouterProduit,
//                         icon: const Icon(Icons.add),
//                         label: const Text("Ajouter"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green[700],
//                           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }




// import 'dart:io' show File;
// import 'dart:typed_data';
// import 'package:flutter/foundation.dart'; // kIsWeb
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class AjouterProduitPage extends StatefulWidget {
//   @override
//   _AjouterProduitPageState createState() => _AjouterProduitPageState();
// }

// class _AjouterProduitPageState extends State<AjouterProduitPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nomController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _prixController = TextEditingController();
//   String _categorie = 'Toutes catégories';
//   List<File> _imagesFiles = [];
//   List<Uint8List> _webImages = [];
//   bool _loading = false;

//   /// 🔹 Infos Cloudinary
//   final String cloudName = "dn2hrc8d5";
//   final String uploadPreset = "marketplace_preset";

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

//   /// Sélection multiple d'images (max 5)
//   Future<void> _pickImages() async {
//     final picker = ImagePicker();
//     final pickedFiles = await picker.pickMultiImage(imageQuality: 80);

//     if (pickedFiles != null && pickedFiles.isNotEmpty) {
//       final limitedFiles = pickedFiles.take(5).toList(); // max 5

//       if (kIsWeb) {
//         // Web => lire en mémoire (Uint8List)
//         final imagesData = await Future.wait(
//           limitedFiles.map((file) => file.readAsBytes()),
//         );
//         setState(() {
//           _webImages = imagesData;
//         });
//       } else {
//         // Mobile => utiliser File
//         setState(() {
//           _imagesFiles = limitedFiles.map((x) => File(x.path)).toList();
//         });
//       }
//     }
//   }

//   /// Upload toutes les images vers Cloudinary
//   Future<List<String>?> _uploadImagesToCloudinary() async {
//     List<String> urls = [];
//     try {
//       if (kIsWeb) {
//         for (var imgBytes in _webImages) {
//           final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
//           var request = http.MultipartRequest('POST', uri);
//           request.fields['upload_preset'] = uploadPreset;
//           request.files.add(http.MultipartFile.fromBytes('file', imgBytes, filename: 'upload.jpg'));

//           var response = await request.send();
//           if (response.statusCode == 200) {
//             var responseData = await response.stream.bytesToString();
//             var jsonData = json.decode(responseData);
//             urls.add(jsonData['secure_url']);
//           } else {
//             print("Erreur Cloudinary: ${response.statusCode}");
//             return null;
//           }
//         }
//       } else {
//         for (var file in _imagesFiles) {
//           final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
//           var request = http.MultipartRequest('POST', uri);
//           request.fields['upload_preset'] = uploadPreset;
//           request.files.add(await http.MultipartFile.fromPath('file', file.path));

//           var response = await request.send();
//           if (response.statusCode == 200) {
//             var responseData = await response.stream.bytesToString();
//             var jsonData = json.decode(responseData);
//             urls.add(jsonData['secure_url']);
//           } else {
//             print("Erreur Cloudinary: ${response.statusCode}");
//             return null;
//           }
//         }
//       }
//       return urls;
//     } catch (e) {
//       print("Erreur upload Cloudinary: $e");
//       return null;
//     }
//   }

//   /// Ajout du produit
//   Future<void> _ajouterProduit() async {
//     if (!_formKey.currentState!.validate() ||
//         (kIsWeb ? _webImages.isEmpty : _imagesFiles.isEmpty)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez remplir tous les champs et choisir au moins une image")),
//       );
//       return;
//     }

//     setState(() => _loading = true);

//     try {
//       final vendeur = FirebaseAuth.instance.currentUser;
//       if (vendeur == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Vous devez être connecté")),
//         );
//         return;
//       }

//       /// Upload images
//       List<String>? imageUrls = await _uploadImagesToCloudinary();
//       if (imageUrls == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Erreur lors de l'upload des images")),
//         );
//         return;
//       }

//       /// Infos vendeur
//       DocumentSnapshot vendeurDoc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(vendeur.uid)
//           .get();

//       String vendeurNom = vendeurDoc['nom'] ?? 'Vendeur inconnu';
//       String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';

//       /// Sauvegarde Firestore
//       await FirebaseFirestore.instance.collection('produits').add({
//         'nom': _nomController.text.trim(),
//         'description': _descriptionController.text.trim(),
//         'prix': double.tryParse(_prixController.text) ?? 0,
//         'categorie': _categorie,
//         'imagesUrls': imageUrls, // Liste d'images
//         'vendeurId': vendeur.uid,
//         'vendeurNom': vendeurNom,
//         'vendeurWhatsApp': vendeurWhatsApp,
//         'photoUrl': photoProfilVendeur, // <-- ICI tu ajoutes l'URL de la photo

//         'dateAjout': FieldValue.serverTimestamp(),
//       });

//       Navigator.pop(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Produit ajouté avec succès ✅")),
//       );
//     } catch (e) {
//       print("Erreur ajout produit: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Erreur: $e")),
//       );
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Ajouter un produit"),
//         backgroundColor: Colors.green[700],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16),
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       GestureDetector(
//                         onTap: _pickImages,
//                         child: Container(
//                           height: 150,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.grey[200],
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: (kIsWeb ? _webImages.isNotEmpty : _imagesFiles.isNotEmpty)
//                               ? ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: kIsWeb ? _webImages.length : _imagesFiles.length,
//                                   itemBuilder: (context, index) {
//                                     return Padding(
//                                       padding: const EdgeInsets.all(4.0),
//                                       child: kIsWeb
//                                           ? Image.memory(_webImages[index], width: 120, fit: BoxFit.cover)
//                                           : Image.file(_imagesFiles[index], width: 120, fit: BoxFit.cover),
//                                     );
//                                   },
//                                 )
//                               : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _nomController,
//                         decoration: const InputDecoration(labelText: "Nom du produit"),
//                         validator: (v) => v!.isEmpty ? "Nom requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _descriptionController,
//                         decoration: const InputDecoration(labelText: "Description"),
//                         maxLines: 3,
//                         validator: (v) => v!.isEmpty ? "Description requise" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _prixController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: "Prix (FCFA)"),
//                         validator: (v) => v!.isEmpty ? "Prix requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         value: _categorie,
//                         items: _categories.map((cat) {
//                           return DropdownMenuItem(value: cat, child: Text(cat));
//                         }).toList(),
//                         onChanged: (val) => setState(() => _categorie = val!),
//                         decoration: const InputDecoration(labelText: "Catégorie"),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton.icon(
//                         onPressed: _ajouterProduit,
//                         icon: const Icon(Icons.add),
//                         label: const Text("Ajouter"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green[700],
//                           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }




// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class AjouterProduitPage extends StatefulWidget {
//   @override
//   _AjouterProduitPageState createState() => _AjouterProduitPageState();
// }

// class _AjouterProduitPageState extends State<AjouterProduitPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nomController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _prixController = TextEditingController();
//   String _categorie = 'Toutes catégories';
//   List<File> _imagesFiles = [];
//   bool _loading = false;

//   /// 🔹 Infos Cloudinary
//   final String cloudName = "dn2hrc8d5";
//   final String uploadPreset = "marketplace_preset";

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

//   /// Sélection multiple d'images (max 5)
//   Future<void> _pickImages() async {
//     final picker = ImagePicker();
//     final pickedFiles = await picker.pickMultiImage(imageQuality: 80);

//     if (pickedFiles != null && pickedFiles.isNotEmpty) {
//       final limitedFiles = pickedFiles.take(5).toList(); // max 5
//       setState(() {
//         _imagesFiles = limitedFiles.map((x) => File(x.path)).toList();
//       });
//     }
//   }

//   /// Upload toutes les images vers Cloudinary
//   Future<List<String>?> _uploadImagesToCloudinary(List<File> files) async {
//     List<String> urls = [];
//     try {
//       for (var file in files) {
//         final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
//         var request = http.MultipartRequest('POST', uri);
//         request.fields['upload_preset'] = uploadPreset;
//         request.files.add(await http.MultipartFile.fromPath('file', file.path));

//         var response = await request.send();
//         if (response.statusCode == 200) {
//           var responseData = await response.stream.bytesToString();
//           var jsonData = json.decode(responseData);
//           urls.add(jsonData['secure_url']);
//         } else {
//           print("Erreur Cloudinary: ${response.statusCode}");
//           return null;
//         }
//       }
//       return urls;
//     } catch (e) {
//       print("Erreur upload Cloudinary: $e");
//       return null;
//     }
//   }

//   /// Ajout du produit
//   Future<void> _ajouterProduit() async {
//     if (!_formKey.currentState!.validate() || _imagesFiles.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez remplir tous les champs et choisir au moins une image")),
//       );
//       return;
//     }

//     setState(() => _loading = true);

//     try {
//       final vendeur = FirebaseAuth.instance.currentUser;
//       if (vendeur == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Vous devez être connecté")),
//         );
//         return;
//       }

//       /// Upload images
//       List<String>? imageUrls = await _uploadImagesToCloudinary(_imagesFiles);
//       if (imageUrls == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Erreur lors de l'upload des images")),
//         );
//         return;
//       }

//       /// Infos vendeur
//       DocumentSnapshot vendeurDoc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(vendeur.uid)
//           .get();

//       String vendeurNom = vendeurDoc['nom'] ?? 'Vendeur inconnu';
//       String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';

//       /// Sauvegarde Firestore
//       await FirebaseFirestore.instance.collection('produits').add({
//         'nom': _nomController.text.trim(),
//         'description': _descriptionController.text.trim(),
//         'prix': double.tryParse(_prixController.text) ?? 0,
//         'categorie': _categorie,
//         'imagesUrls': imageUrls, // Liste d'images
//         'vendeurId': vendeur.uid,
//         'vendeurNom': vendeurNom,
//         'vendeurWhatsApp': vendeurWhatsApp,
//         'dateAjout': FieldValue.serverTimestamp(),
//       });

//       Navigator.pop(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Produit ajouté avec succès ✅")),
//       );
//     } catch (e) {
//       print("Erreur ajout produit: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Erreur: $e")),
//       );
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Ajouter un produit"),
//         backgroundColor: Colors.green[700],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16),
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       GestureDetector(
//                         onTap: _pickImages,
//                         child: Container(
//                           height: 150,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.grey[200],
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: _imagesFiles.isNotEmpty
//                               ? ListView.builder(
//                                   scrollDirection: Axis.horizontal,
//                                   itemCount: _imagesFiles.length,
//                                   itemBuilder: (context, index) {
//                                     return Padding(
//                                       padding: const EdgeInsets.all(4.0),
//                                       child: Image.file(
//                                         _imagesFiles[index],
//                                         width: 120,
//                                         fit: BoxFit.cover,
//                                       ),
//                                     );
//                                   },
//                                 )
//                               : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _nomController,
//                         decoration: const InputDecoration(labelText: "Nom du produit"),
//                         validator: (v) => v!.isEmpty ? "Nom requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _descriptionController,
//                         decoration: const InputDecoration(labelText: "Description"),
//                         maxLines: 3,
//                         validator: (v) => v!.isEmpty ? "Description requise" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _prixController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: "Prix (FCFA)"),
//                         validator: (v) => v!.isEmpty ? "Prix requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         value: _categorie,
//                         items: _categories.map((cat) {
//                           return DropdownMenuItem(value: cat, child: Text(cat));
//                         }).toList(),
//                         onChanged: (val) => setState(() => _categorie = val!),
//                         decoration: const InputDecoration(labelText: "Catégorie"),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton.icon(
//                         onPressed: _ajouterProduit,
//                         icon: const Icon(Icons.add),
//                         label: const Text("Ajouter"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green[700],
//                           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }



// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class AjouterProduitPage extends StatefulWidget {
//   @override
//   _AjouterProduitPageState createState() => _AjouterProduitPageState();
// }

// class _AjouterProduitPageState extends State<AjouterProduitPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nomController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _prixController = TextEditingController();
//   String _categorie = 'Toutes catégories';
//   File? _imageFile;
//   bool _loading = false;

//   /// 🔹 Remplace ici avec tes infos Cloudinary
//   final String cloudName = "dn2hrc8d5";
//   final String uploadPreset = "marketplace_preset";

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

//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
//     if (picked != null) {
//       setState(() {
//         _imageFile = File(picked.path);
//       });
//     }
//   }

//   /// 🔹 Upload image vers Cloudinary
//   Future<String?> _uploadImageToCloudinary(File file) async {
//     try {
//       final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
//       var request = http.MultipartRequest('POST', uri);

//       request.fields['upload_preset'] = uploadPreset;
//       request.files.add(await http.MultipartFile.fromPath('file', file.path));

//       var response = await request.send();
//       if (response.statusCode == 200) {
//         var responseData = await response.stream.bytesToString();
//         var jsonData = json.decode(responseData);
//         return jsonData['secure_url']; // URL directe de l'image
//       } else {
//         print("Erreur Cloudinary: ${response.statusCode}");
//         return null;
//       }
//     } catch (e) {
//       print("Erreur upload Cloudinary: $e");
//       return null;
//     }
//   }

//   Future<void> _ajouterProduit() async {
//     if (!_formKey.currentState!.validate() || _imageFile == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez remplir tous les champs et choisir une image")),
//       );
//       return;
//     }

//     setState(() => _loading = true);

//     try {
//       final vendeur = FirebaseAuth.instance.currentUser;
//       if (vendeur == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Vous devez être connecté")),
//         );
//         return;
//       }

//       /// 🔹 Upload image vers Cloudinary
//       String? imageUrl = await _uploadImageToCloudinary(_imageFile!);
//       if (imageUrl == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Erreur lors de l'upload de l'image")),
//         );
//         return;
//       }

//       /// 🔹 Récupérer infos vendeur depuis Firestore
//       DocumentSnapshot vendeurDoc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(vendeur.uid)
//           .get();

//       String vendeurNom = vendeurDoc['nom'] ?? 'Vendeur inconnu';
//       String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';

//       /// 🔹 Enregistrer dans Firestore
//       await FirebaseFirestore.instance.collection('produits').add({
//         'nom': _nomController.text.trim(),
//         'description': _descriptionController.text.trim(),
//         'prix': double.tryParse(_prixController.text) ?? 0,
//         'categorie': _categorie,
//         'imageUrl': imageUrl,
//         'vendeurId': vendeur.uid,
//         'vendeurNom': vendeurNom,
//         'vendeurWhatsApp': vendeurWhatsApp,
//         'dateAjout': FieldValue.serverTimestamp(),
//       });

//       Navigator.pop(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Produit ajouté avec succès ✅")),
//       );
//     } catch (e) {
//       print("Erreur ajout produit: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Erreur: $e")),
//       );
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Ajouter un produit"),
//         backgroundColor: Colors.green[700],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16),
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       GestureDetector(
//                         onTap: _pickImage,
//                         child: Container(
//                           height: 150,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.grey[200],
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: _imageFile != null
//                               ? Image.file(_imageFile!, fit: BoxFit.cover)
//                               : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _nomController,
//                         decoration: const InputDecoration(labelText: "Nom du produit"),
//                         validator: (v) => v!.isEmpty ? "Nom requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _descriptionController,
//                         decoration: const InputDecoration(labelText: "Description"),
//                         maxLines: 3,
//                         validator: (v) => v!.isEmpty ? "Description requise" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _prixController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: "Prix (FCFA)"),
//                         validator: (v) => v!.isEmpty ? "Prix requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         value: _categorie,
//                         items: _categories.map((cat) {
//                           return DropdownMenuItem(value: cat, child: Text(cat));
//                         }).toList(),
//                         onChanged: (val) => setState(() => _categorie = val!),
//                         decoration: const InputDecoration(labelText: "Catégorie"),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton.icon(
//                         onPressed: _ajouterProduit,
//                         icon: const Icon(Icons.add),
//                         label: const Text("Ajouter"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green[700],
//                           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }



// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:image_picker/image_picker.dart';

// class AjouterProduitPage extends StatefulWidget {
//   @override
//   _AjouterProduitPageState createState() => _AjouterProduitPageState();
// }

// class _AjouterProduitPageState extends State<AjouterProduitPage> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nomController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _prixController = TextEditingController();
//   String _categorie = 'Toutes catégories';
//   File? _imageFile;
//   bool _loading = false;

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

//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
//     if (picked != null) {
//       setState(() {
//         _imageFile = File(picked.path);
//       });
//     }
//   }

//   Future<String?> _uploadImage(File file) async {
//     try {
//       String fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
//       Reference ref = FirebaseStorage.instance.ref().child("produits/$fileName");
//       await ref.putFile(file);
//       return await ref.getDownloadURL();
//     } catch (e) {
//       print("Erreur upload image: $e");
//       return null;
//     }
//   }

//   Future<void> _ajouterProduit() async {
//     if (!_formKey.currentState!.validate() || _imageFile == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez remplir tous les champs et choisir une image")),
//       );
//       return;
//     }

//     setState(() => _loading = true);

//     try {
//       final vendeur = FirebaseAuth.instance.currentUser;
//       if (vendeur == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Vous devez être connecté")),
//         );
//         return;
//       }

//       // 🔹 Upload image
//       String? imageUrl = await _uploadImage(_imageFile!);
//       if (imageUrl == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Erreur lors de l'upload de l'image")),
//         );
//         return;
//       }

//       // 🔹 Récupérer infos vendeur depuis Firestore
//       DocumentSnapshot vendeurDoc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(vendeur.uid)
//           .get();

//       String vendeurNom = vendeurDoc['nom'] ?? 'Vendeur inconnu';
//       String vendeurWhatsApp = vendeurDoc['whatsapp'] ?? '';

//       // 🔹 Enregistrer dans Firestore
//       await FirebaseFirestore.instance.collection('produits').add({
//         'nom': _nomController.text.trim(),
//         'description': _descriptionController.text.trim(),
//         'prix': double.tryParse(_prixController.text) ?? 0,
//         'categorie': _categorie,
//         'imageUrl': imageUrl,
//         'vendeurId': vendeur.uid,
//         'vendeurNom': vendeurNom,
//         'vendeurWhatsApp': vendeurWhatsApp,
//         'dateAjout': FieldValue.serverTimestamp(),
//       });

//       Navigator.pop(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Produit ajouté avec succès ✅")),
//       );
//     } catch (e) {
//       print("Erreur ajout produit: $e");
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Erreur: $e")),
//       );
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Ajouter un produit"),
//         backgroundColor: Colors.green[700],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16),
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       GestureDetector(
//                         onTap: _pickImage,
//                         child: Container(
//                           height: 150,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: Colors.grey[200],
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: _imageFile != null
//                               ? Image.file(_imageFile!, fit: BoxFit.cover)
//                               : const Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _nomController,
//                         decoration: const InputDecoration(labelText: "Nom du produit"),
//                         validator: (v) => v!.isEmpty ? "Nom requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _descriptionController,
//                         decoration: const InputDecoration(labelText: "Description"),
//                         maxLines: 3,
//                         validator: (v) => v!.isEmpty ? "Description requise" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       TextFormField(
//                         controller: _prixController,
//                         keyboardType: TextInputType.number,
//                         decoration: const InputDecoration(labelText: "Prix (FCFA)"),
//                         validator: (v) => v!.isEmpty ? "Prix requis" : null,
//                       ),
//                       const SizedBox(height: 12),
//                       DropdownButtonFormField<String>(
//                         value: _categorie,
//                         items: _categories.map((cat) {
//                           return DropdownMenuItem(value: cat, child: Text(cat));
//                         }).toList(),
//                         onChanged: (val) => setState(() => _categorie = val!),
//                         decoration: const InputDecoration(labelText: "Catégorie"),
//                       ),
//                       const SizedBox(height: 20),
//                       ElevatedButton.icon(
//                         onPressed: _ajouterProduit,
//                         icon: const Icon(Icons.add),
//                         label: const Text("Ajouter"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.green[700],
//                           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }
