import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // kIsWeb
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
// import 'AProposPage.dart';
import 'loginPage.dart';

class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final User? user = FirebaseAuth.instance.currentUser;

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  File? _imageFile; // Mobile
  Uint8List? _webImageBytes; // Web
  String? _photoUrl;
  bool _loading = false;

  /// 🔹 Cloudinary infos
  final String cloudName = "dn2hrc8d5";
  final String uploadPreset = "marketplace_preset";

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('utilisateurs')
          .doc(user!.uid)
          .get();

      setState(() {
        _nomController.text = doc['nom'] ?? '';
        _whatsappController.text = doc['whatsapp'] ?? '';
        _photoUrl = doc['photo'] ?? '';
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _imageFile = null;
          _photoUrl = null;
        });
      } else {
        setState(() {
          _imageFile = File(picked.path);
          _webImageBytes = null;
          _photoUrl = null;
        });
      }
    }
  }

  Future<String?> _uploadImageToCloudinary() async {
    try {
      final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
      var request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;

      if (kIsWeb && _webImageBytes != null) {
        request.files.add(http.MultipartFile.fromBytes('file', _webImageBytes!, filename: 'upload.png'));
      } else if (!kIsWeb && _imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('file', _imageFile!.path));
      } else {
        return _photoUrl; // Pas de nouvelle image à uploader
      }

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var jsonData = json.decode(responseData);
        return jsonData['secure_url'];
      }
      return null;
    } catch (e) {
      print("Erreur upload Cloudinary: $e");
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (user == null) return;

    setState(() => _loading = true);

    String? photoUrl = _photoUrl;

    // Upload si image locale choisie
    if ((_imageFile != null) || (_webImageBytes != null)) {
      String? uploadedUrl = await _uploadImageToCloudinary();
      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        photoUrl = uploadedUrl;
        setState(() {
          _photoUrl = photoUrl;
          _imageFile = null;
          _webImageBytes = null;
        });
      }
    }

    // Image par défaut si rien
    if (photoUrl == null || photoUrl.isEmpty) {
      photoUrl = "https://res.cloudinary.com/$cloudName/image/upload/v1730000000/default_profile.png";
    }

    // 🔹 Token FCM
    final fcm = FirebaseMessaging.instance;
    final token = await fcm.getToken();

    await FirebaseFirestore.instance.collection('utilisateurs').doc(user!.uid).set({
      'nom': _nomController.text.trim(),
      'whatsapp': _whatsappController.text.trim(),
      'photo': photoUrl,
      'email': user!.email ?? '',
      'fcmToken': token,
      'profilComplet': true,
    }, SetOptions(merge: true));

    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profil mis à jour ✅")),
    );
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(
        title: const Text("Mon Profil"),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: "Se déconnecter",
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundImage: _webImageBytes != null
                              ? MemoryImage(_webImageBytes!)
                              : _imageFile != null
                                  ? FileImage(_imageFile!)
                                  : (_photoUrl != null && _photoUrl!.isNotEmpty
                                      ? NetworkImage(_photoUrl!)
                                      : const AssetImage('assets/images/bonwaz.png')) as ImageProvider,
                          onBackgroundImageError: (_, __) {
                            debugPrint("Erreur lors du chargement de l'image");
                          },
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.camera_alt, size: 20, color: Colors.green[700]),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nomController,
                    decoration: InputDecoration(
                      labelText: "Nom",
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _whatsappController,
                    decoration: InputDecoration(
                      labelText: "Numéro WhatsApp",
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save),
                    label: const Text("Enregistrer"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // OutlinedButton.icon(
                  //   onPressed: () {
                  //     Navigator.push(context, MaterialPageRoute(builder: (_) => AProposPage()));
                  //   },
                  //   icon: const Icon(Icons.info_outline),
                  //   label: const Text("À propos de l'application"),
                  //   style: OutlinedButton.styleFrom(
                  //     foregroundColor: Colors.orange[700],
                  //     side: BorderSide(color: Colors.orange[700]!),
                  //     padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  //   ),
                  // ),
                ],
              ),
            ),
    );
  }
}



// import 'dart:io';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'AProposPage.dart';
// import 'loginPage.dart';

// class ProfilePage extends StatefulWidget {
//   @override
//   _ProfilePageState createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   final User? user = FirebaseAuth.instance.currentUser;

//   final TextEditingController _nomController = TextEditingController();
//   final TextEditingController _whatsappController = TextEditingController();

//   File? _imageFile;
//   bool _loading = false;

//   /// 🔹 Cloudinary infos
//   final String cloudName = "dn2hrc8d5";
//   final String uploadPreset = "marketplace_preset";

//   String? _photoUrl;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     if (user != null) {
//       DocumentSnapshot doc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(user!.uid)
//           .get();

//       setState(() {
//         _nomController.text = doc['nom'] ?? '';
//         _whatsappController.text = doc['whatsapp'] ?? '';
//         _photoUrl = doc['photo'] ?? '';
//       });
//     }
//   }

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
//         return jsonData['secure_url'];
//       }
//       return null;
//     } catch (e) {
//       print("Erreur upload Cloudinary: $e");
//       return null;
//     }
//   }

//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
//     if (picked != null) {
//       setState(() => 
//       _imageFile = File(picked.path));
//       _photoUrl = null; // Pour forcer l'affichage de l'image locale, pas celle du réseau
//     }
//   }

//   Future<void> _saveProfile() async {
//      if (user == null) return;

//   setState(() => _loading = true);

//   String? photoUrl = _photoUrl;

//   // 📌 Si on a choisi une image locale → upload vers Cloudinary
//   if (_imageFile != null) {
//     print("📤 Upload de l'image vers Cloudinary...");
//     String? uploadedUrl = await _uploadImageToCloudinary(_imageFile!);
//     print("✅ URL reçue de Cloudinary: $uploadedUrl");

//     if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
//       photoUrl = uploadedUrl;
//       setState(() {
//         _photoUrl = photoUrl; // maj pour affichage futur
//         _imageFile = null; // on vide l'image locale
//       });
//     } else {
//       print("❌ Upload Cloudinary échoué !");
//     }
//   }

//   // 📌 Si aucune image et aucun upload → mettre image par défaut
//   if (photoUrl == null || photoUrl.isEmpty) {
//     photoUrl = "https://res.cloudinary.com/$cloudName/image/upload/v1730000000/default_profile.png";
//     print("⚠️ Aucune image fournie, image par défaut appliquée");
//   }

//   // 🔹 Récupération du token FCM
//   final fcm = FirebaseMessaging.instance;
//   final token = await fcm.getToken();

//   await FirebaseFirestore.instance.collection('utilisateurs').doc(user!.uid).set({
//     'nom': _nomController.text.trim(),
//     'whatsapp': _whatsappController.text.trim(),
//     'photo': photoUrl,
//     'email': user!.email ?? '',
//     'fcmToken': token,
//     'profilComplet': true,
//   }, SetOptions(merge: true));

//   setState(() => _loading = false);

//   ScaffoldMessenger.of(context).showSnackBar(
//     const SnackBar(content: Text("Profil mis à jour ✅")),
//   );
//   //     if (user == null) return;

//   // setState(() => _loading = true);

//   // String? photoUrl = _photoUrl;

//   // if (_imageFile != null) {
//   //   String? uploadedUrl = await _uploadImageToCloudinary(_imageFile!);
//   //   if (uploadedUrl != null) {
//   //     photoUrl = uploadedUrl;
//   //      setState(() {
//   //       _photoUrl = photoUrl; // Mets à jour la photo URL pour affichage futur
//   //       _imageFile = null; // on clear image locale car on a l'URL
//   //     });
//   //   }
//   // }

//   // // 🔹 Récupération du token FCM
//   // final fcm = FirebaseMessaging.instance;
//   // final token = await fcm.getToken();

//   // await FirebaseFirestore.instance.collection('utilisateurs').doc(user!.uid).set({
//   //   'nom': _nomController.text.trim(),
//   //   'whatsapp': _whatsappController.text.trim(),
//   //   'photo': photoUrl ?? '',
//   //   'email': user!.email ?? '',
//   //   'fcmToken': token, // 🔹 Sauvegarde du token
//   //   'profilComplet': true, // 🔹 Indique que le profil est terminé
//   // }, SetOptions(merge: true));

//   // setState(() => _loading = false);

//   // ScaffoldMessenger.of(context).showSnackBar(
//   //   const SnackBar(content: Text("Profil mis à jour ✅")),
//   // );
 
//   }

//   void _logout() async {
//     await FirebaseAuth.instance.signOut();
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => LoginPage()),
//       (route) => false,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.green[50],
//       appBar: AppBar(
//         title: const Text("Mon Profil"),
//         backgroundColor: Colors.green[700],
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: _logout,
//             tooltip: "Se déconnecter",
//           )
//         ],
//       ),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   GestureDetector(
//                     onTap: _pickImage,
//                     child: Stack(
//                       children: [
//                         CircleAvatar(
//                                               radius: 50,
//                     backgroundImage: _imageFile != null
//                         ? FileImage(_imageFile!)
//                         : (_photoUrl != null && _photoUrl!.isNotEmpty
//                             ? NetworkImage(_photoUrl!)
//                             : const AssetImage('assets/images/bonwaz.png')) as ImageProvider<Object>,
//                     onBackgroundImageError: (_, __) {
//                       // Optionnel : log en cas d'erreur
//                       debugPrint("Erreur lors du chargement de l'image");
//                     },
//                                       //       radius: 65,
//                     //       backgroundColor: Colors.grey[300],
//                     //       backgroundImage: _imageFile != null
//                     // ? FileImage(_imageFile!)
//                     // : _photoUrl != null && _photoUrl!.isNotEmpty
//                     //     ? NetworkImage(_photoUrl!)
//                     //     : const AssetImage('assets/images/bonwaz.png'),
//                           // backgroundImage: _imageFile != null
//                           //     ? FileImage(_imageFile!)
//                           //     : (_photoUrl != null && _photoUrl!.isNotEmpty
//                           //         ? NetworkImage(_photoUrl!)
//                           //         : const AssetImage('assets/images/bonwaz.png')) as ImageProvider,
//                         ),
//                         Positioned(
//                           bottom: 0,
//                           right: 4,
//                           child: Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(Icons.camera_alt, size: 20, color: Colors.green[700]),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   TextField(
//                     controller: _nomController,
//                     decoration: InputDecoration(
//                       labelText: "Nom",
//                       prefixIcon: const Icon(Icons.person),
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                       filled: true,
//                       fillColor: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   TextField(
//                     controller: _whatsappController,
//                     decoration: InputDecoration(
//                       labelText: "Numéro WhatsApp",
//                       prefixIcon: const Icon(Icons.phone),
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                       filled: true,
//                       fillColor: Colors.white,
//                     ),
//                     keyboardType: TextInputType.phone,
//                   ),
//                   const SizedBox(height: 20),

//                   ElevatedButton.icon(
//                     onPressed: _saveProfile,
//                     icon: const Icon(Icons.save),
//                     label: const Text("Enregistrer"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green[700],
//                       padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 40),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   OutlinedButton.icon(
//                     onPressed: () {
//                       Navigator.push(context, MaterialPageRoute(builder: (_) => AProposPage()));
//                     },
//                     icon: const Icon(Icons.info_outline),
//                     label: const Text("À propos de l'application"),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: Colors.orange[700],
//                       side: BorderSide(color: Colors.orange[700]!),
//                       padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }



// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'AProposPage.dart';
// import 'loginPage.dart';

// class ProfilePage extends StatefulWidget {
//   @override
//   _ProfilePageState createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   final User? user = FirebaseAuth.instance.currentUser;

//   TextEditingController _nomController = TextEditingController();
//   TextEditingController _whatsappController = TextEditingController();

//   File? _imageFile;
//   bool _loading = false;

//   /// 🔹 Cloudinary infos
//   final String cloudName = "dn2hrc8d5";
//   final String uploadPreset = "marketplace_preset";

//   String? _photoUrl;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     if (user != null) {
//       DocumentSnapshot doc = await FirebaseFirestore.instance
//           .collection('utilisateurs')
//           .doc(user!.uid)
//           .get();

//       setState(() {
//         _nomController.text = doc['nom'] ?? '';
//         _whatsappController.text = doc['whatsapp'] ?? '';
//         _photoUrl = doc['photo'] ?? '';
//       });
//     }
//   }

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
//         return jsonData['secure_url'];
//       } else {
//         print("Erreur Cloudinary: ${response.statusCode}");
//         return null;
//       }
//     } catch (e) {
//       print("Erreur upload Cloudinary: $e");
//       return null;
//     }
//   }

//   Future<void> _pickImage() async {
//     final picker = ImagePicker();
//     final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
//     if (picked != null) {
//       setState(() {
//         _imageFile = File(picked.path);
//       });
//     }
//   }

//   Future<void> _saveProfile() async {
//     if (user == null) return;

//     setState(() => _loading = true);

//     String? photoUrl = _photoUrl;

//     if (_imageFile != null) {
//       String? uploadedUrl = await _uploadImageToCloudinary(_imageFile!);
//       if (uploadedUrl != null) {
//         photoUrl = uploadedUrl;
//       }
//     }

//     await FirebaseFirestore.instance.collection('utilisateurs').doc(user!.uid).set({
//       'nom': _nomController.text.trim(),
//       'whatsapp': _whatsappController.text.trim(),
//       'photo': photoUrl ?? '',
//       'email': user!.email ?? '',
//     }, SetOptions(merge: true));

//     setState(() => _loading = false);

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("Profil mis à jour ✅")),
//     );
//   }

//   void _logout() async {
//     await FirebaseAuth.instance.signOut();
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => LoginPage()),
//       (route) => false,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Mon Profil"),
//         backgroundColor: Colors.green[700],
//         actions: [
//           IconButton(
//             icon: Icon(Icons.logout),
//             onPressed: _logout,
//           )
//         ],
//       ),
//       body: _loading
//           ? Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   GestureDetector(
//                     onTap: _pickImage,
//                     child: CircleAvatar(
//                       radius: 60,
//                       backgroundImage: _imageFile != null
//                           ? FileImage(_imageFile!)
//                           : (_photoUrl != null && _photoUrl!.isNotEmpty
//                               ? NetworkImage(_photoUrl!)
//                               : AssetImage('assets/default_avatar.png')) as ImageProvider,
//                       child: Align(
//                         alignment: Alignment.bottomRight,
//                         child: CircleAvatar(
//                           radius: 18,
//                           backgroundColor: Colors.white,
//                           child: Icon(Icons.camera_alt, size: 20, color: Colors.green[700]),
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   TextField(
//                     controller: _nomController,
//                     decoration: InputDecoration(
//                       labelText: "Nom",
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                       filled: true,
//                       fillColor: Colors.white,
//                     ),
//                   ),
//                   SizedBox(height: 12),
//                   TextField(
//                     controller: _whatsappController,
//                     decoration: InputDecoration(
//                       labelText: "Numéro WhatsApp",
//                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                       filled: true,
//                       fillColor: Colors.white,
//                     ),
//                     keyboardType: TextInputType.phone,
//                   ),
//                   SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: _saveProfile,
//                     icon: Icon(Icons.save),
//                     label: Text("Enregistrer"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.green[700],
//                       padding: EdgeInsets.symmetric(vertical: 14, horizontal: 40),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => AProposPage()),
//                       );
//                     },
//                     icon: Icon(Icons.shopping_bag),
//                     label: Text("A propos de l application"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.orange[700],
//                       padding: EdgeInsets.symmetric(vertical: 14, horizontal: 40),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }
