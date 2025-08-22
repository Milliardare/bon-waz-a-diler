import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AjouterArticlePage extends StatefulWidget {
  @override
  _AjouterArticlePageState createState() => _AjouterArticlePageState();
}

class _AjouterArticlePageState extends State<AjouterArticlePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _contenuController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  String _categorie = 'Toutes catégories';
  List<File> _imagesFiles = [];
  List<Uint8List> _webImages = [];
  bool _loading = false;

  String? photoProfilAuteur;

  final String cloudName = "dn2hrc8d5";
  final String uploadPreset = "marketplace_preset";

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

  @override
  void initState() {
    super.initState();
    _loadPhotoProfilAuteur();
  }

  Future<void> _loadPhotoProfilAuteur() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();
      setState(() {
        photoProfilAuteur = doc['photo'] ?? '';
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
        setState(() {
          _webImages = imagesData;
        });
      } else {
        setState(() {
          _imagesFiles = limitedFiles.map((x) => File(x.path)).toList();
        });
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
          } else {
            print("Erreur Cloudinary: ${response.statusCode}");
            return null;
          }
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
          } else {
            print("Erreur Cloudinary: ${response.statusCode}");
            return null;
          }
        }
      }
      return urls;
    } catch (e) {
      print("Erreur upload Cloudinary: $e");
      return null;
    }
  }

  Future<void> _ajouterArticle() async {
    if (!_formKey.currentState!.validate() ||
        (kIsWeb ? _webImages.isEmpty : _imagesFiles.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs et choisir au moins une image")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final auteur = FirebaseAuth.instance.currentUser;
      if (auteur == null) {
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

      DocumentSnapshot auteurDoc = await FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(auteur.uid)
          .get();

      String auteurNom = auteurDoc['nom'] ?? 'Auteur inconnu';
      String auteurContact = auteurDoc['whatsapp'] ?? '';

      await FirebaseFirestore.instance.collection('articles').add({
        'titre': _titreController.text.trim(),
        'description': _contenuController.text.trim(),
        // 'contenu': _contenuController.text.trim(),
        'prix': double.tryParse(_prixController.text) ?? 0,
        'categorie': _categorie,
        'imagesUrls': imageUrls,
        'auteurId': auteur.uid,
        'auteurNom': auteurNom,
        'auteurContact': auteurContact,
        'photoProfil': photoProfilAuteur ?? '',
        'dateAjout': FieldValue.serverTimestamp(),
      });

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Article ajouté avec succès ✅")),
      );
    } catch (e) {
      print("Erreur ajout article: $e");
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
        title: const Text("Ajouter un article"),
        backgroundColor: Colors.green[700],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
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
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titreController,
                        decoration: const InputDecoration(labelText: "Titre de l'article"),
                        validator: (v) => v!.isEmpty ? "Titre requis" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _contenuController,
                        decoration: const InputDecoration(labelText: "Contenu"),
                        maxLines: 3,
                        validator: (v) => v!.isEmpty ? "Contenu requis" : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _prixController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: "Prix (FCFA)"),
                        validator: (v) => v!.isEmpty ? "Prix requis" : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _categorie,
                        items: _categories.map((cat) {
                          return DropdownMenuItem(value: cat, child: Text(cat));
                        }).toList(),
                        onChanged: (val) => setState(() => _categorie = val!),
                        decoration: const InputDecoration(labelText: "Catégorie"),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _ajouterArticle,
                        icon: const Icon(Icons.add),
                        label: const Text("Ajouter"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
