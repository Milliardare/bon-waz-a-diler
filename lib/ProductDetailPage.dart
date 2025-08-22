import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> produit;
  final List<String> images;
  final String? produitId;

  ProductDetailPage({
    required this.produit,
    required this.images,
    this.produitId,
  });

  @override
  _ProductDetailPageState createState() => _ProductDetailPageState();
}

String getTimeAgo(Timestamp timestamp) {
  final date = timestamp.toDate().toLocal();
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inMinutes < 1) return "À l'instant";
  if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
  if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
  if (difference.inDays == 1) return "Hier";
  return "Il y a ${difference.inDays} jours";
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  Map<String, dynamic>? _replyToComment;

  void _addComment() async {
    final texte = _commentController.text.trim();
    if (texte.isEmpty || widget.produitId == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
      );
      return;
    }

    final userDoc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();
    final displayName = userDoc['nom'] ?? user.displayName ?? 'Utilisateur';
    final photoUrl = userDoc['photo'] ?? user.photoURL ?? '';
    final userId = user.uid;

    await FirebaseFirestore.instance
        .collection('produits')
        .doc(widget.produitId)
        .collection('commentaires')
        .add({
      'texte': texte,
      'date': FieldValue.serverTimestamp(),
      'userId': userId,
      'userName': displayName,
      'userPhoto': photoUrl,
      'replyTo': _replyToComment,
    });

    _commentController.clear();
    setState(() => _replyToComment = null);
  }

  Widget _buildSellerInfo(double screenWidth) {
    final p = widget.produit;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: screenWidth * 0.07,
            backgroundColor: Colors.green[200],
            backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '') ? NetworkImage(p['photoUrl']) : null,
            child: (p['photoUrl'] == null || p['photoUrl'] == '') ? const Icon(Icons.person, color: Colors.white, size: 32) : null,
          ),
          SizedBox(width: screenWidth * 0.035),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p['vendeurNom'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    final numero = p['vendeurWhatsApp'];
                    if (numero != null && numero.toString().isNotEmpty) {
                      launchUrl(Uri.parse('https://wa.me/$numero'));
                    }
                  },
                  child: Text(
                    p['vendeurWhatsApp'] != null && p['vendeurWhatsApp'].toString().isNotEmpty
                        ? "WhatsApp : ${p['vendeurWhatsApp']}"
                        : "WhatsApp : Non renseigné",
                    style: const TextStyle(fontSize: 14, color: Colors.blueAccent, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImages(double screenWidth) {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: screenWidth * 0.7,
      child: PageView(
        children: widget.images.map((img) => ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(img, width: screenWidth, fit: BoxFit.cover),
        )).toList(),
      ),
    );
  }

  Widget _buildDescription(double screenWidth) {
    final p = widget.produit;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03, vertical: 12),
      child: Text(
        p['description'] ?? '',
        style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
      ),
    );
  }

  Widget _buildCommentsList(double screenWidth) {
    if (widget.produitId == null) return const Center(child: Text("Aucun commentaire disponible."));
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('produits')
          .doc(widget.produitId)
          .collection('commentaires')
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final commentaires = snapshot.data!.docs;
        if (commentaires.isEmpty) return const Center(child: Text("Aucun commentaire"));

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: commentaires.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
          itemBuilder: (context, index) {
            final c = commentaires[index].data()! as Map<String, dynamic>;
            final dateString = (c['date'] != null && c['date'] is Timestamp) ? getTimeAgo(c['date']) : "À l'instant";

            return ListTile(
              onTap: () => setState(() => _replyToComment = {'userName': c['userName'], 'texte': c['texte']}),
              leading: CircleAvatar(
                radius: screenWidth * 0.06,
                backgroundImage: (c['userPhoto'] != null && c['userPhoto'] != '') ? NetworkImage(c['userPhoto']) : null,
                child: (c['userPhoto'] == null || c['userPhoto'] == '') ? const Icon(Icons.person, color: Colors.white) : null,
                backgroundColor: Colors.green[200],
              ),
              title: Text(c['userName'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (c['replyTo'] != null)
                    Text("↪ Réponse à ${c['replyTo']['userName']} : ${c['replyTo']['texte']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(c['texte'] ?? '', style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(dateString, style: TextStyle(fontSize: 13, color: Colors.blue.shade300)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCommentInput(double screenWidth) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_replyToComment != null)
          Container(
            color: Colors.grey.shade200,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Répondre à ${_replyToComment!['userName']} : ${_replyToComment!['texte']}",
                    style: const TextStyle(fontStyle: FontStyle.italic),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _replyToComment = null),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, offset: const Offset(0, -2))],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  decoration: InputDecoration(
                    hintText: "Ajouter un commentaire...",
                    filled: true,
                    fillColor: Colors.grey.shade100,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _addComment,
                borderRadius: BorderRadius.circular(30),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final p = widget.produit;

    return Scaffold(
      appBar: AppBar(title: Text(p['nom'] ?? 'Détails'), backgroundColor: Colors.green[700]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSellerInfo(screenWidth),
              const SizedBox(height: 8),
              _buildImages(screenWidth),
              _buildDescription(screenWidth),
              const Divider(height: 1),
              const SizedBox(height: 12),
              const Text("Commentaires", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),
              _buildCommentsList(screenWidth),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomSheet: _buildCommentInput(screenWidth),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId;

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// String getTimeAgo(Timestamp timestamp) {
//   final date = timestamp.toDate().toLocal(); // ← conversion en heure locale
//   final now = DateTime.now();
//   final difference = now.difference(date);

//   if (difference.inMinutes < 1) return "À l'instant";
//   if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
//   if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
//   if (difference.inDays == 1) return "Hier";
//   return "Il y a ${difference.inDays} jours";
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();
//   Map<String, dynamic>? _replyToComment;

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
//       );
//       return;
//     }

//     final userDoc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();
//     final displayName = userDoc['nom'] ?? user.displayName ?? 'Utilisateur';
//     final photoUrl = userDoc['photo'] ?? user.photoURL ?? '';
//     final userId = user.uid;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//       'userId': userId,
//       'userName': displayName,
//       'userPhoto': photoUrl,
//       'replyTo': _replyToComment,
//     });

//     _commentController.clear();
//     setState(() => _replyToComment = null);
//   }

//   Widget _buildSellerInfo(double screenWidth) {
//     final p = widget.produit;
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: screenWidth * 0.07,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '') ? NetworkImage(p['photoUrl']) : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '') ? const Icon(Icons.person, color: Colors.white, size: 32) : null,
//           ),
//           SizedBox(width: screenWidth * 0.035),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(p['vendeurNom'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87)),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       launchUrl(Uri.parse('https://wa.me/$numero'));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null && p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(fontSize: 14, color: Colors.blueAccent, decoration: TextDecoration.underline),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildImages(double screenWidth) {
//     if (widget.images.isEmpty) return const SizedBox.shrink();
//     return SizedBox(
//       height: screenWidth * 0.7,
//       child: PageView(
//         children: widget.images.map((img) => ClipRRect(
//           borderRadius: BorderRadius.circular(12),
//           child: Image.network(img, width: screenWidth, fit: BoxFit.cover),
//         )).toList(),
//       ),
//     );
//   }

//   Widget _buildDescription(double screenWidth) {
//     final p = widget.produit;
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03, vertical: 12),
//       child: Text(
//         p['description'] ?? '',
//         style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }
//   Widget _buildCommentsList(double screenWidth) {
//   if (widget.produitId == null) return const Center(child: Text("Aucun commentaire disponible."));
//   return StreamBuilder<QuerySnapshot>(
//     stream: FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .orderBy('date', descending: true)
//         .snapshots(),
//     builder: (context, snapshot) {
//       if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//       final commentaires = snapshot.data!.docs;
//       if (commentaires.isEmpty) return const Center(child: Text("Aucun commentaire"));

//       return ListView.separated(
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         itemCount: commentaires.length,
//         separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
//         itemBuilder: (context, index) {
//           final c = commentaires[index].data()! as Map<String, dynamic>;

//           // Gestion de la date immédiate si serveur pas encore renvoyé
//           final dateString = (c['date'] != null && c['date'] is Timestamp)
//               ? getTimeAgo(c['date'])
//               : "À l'instant";

//           return ListTile(
//             onTap: () => setState(() => _replyToComment = {'userName': c['userName'], 'texte': c['texte']}),
//             leading: CircleAvatar(
//               radius: screenWidth * 0.06,
//               backgroundImage: (c['userPhoto'] != null && c['userPhoto'] != '') ? NetworkImage(c['userPhoto']) : null,
//               child: (c['userPhoto'] == null || c['userPhoto'] == '') ? const Icon(Icons.person, color: Colors.white) : null,
//               backgroundColor: Colors.green[200],
//             ),
//             title: Text(c['userName'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
//             subtitle: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 if (c['replyTo'] != null)
//                   Text("↪ Réponse à ${c['replyTo']['userName']} : ${c['replyTo']['texte']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
//                 Text(c['texte'] ?? '', style: const TextStyle(fontSize: 14)),
//                 const SizedBox(height: 4),
//                 Text(dateString, style: TextStyle(fontSize: 13, color: Colors.blue.shade300)),
//               ],
//             ),
//           );
//         },
//       );
//     },
//   );
// }


//   // Widget _buildCommentsList(double screenWidth) {
//   //   if (widget.produitId == null) return const Center(child: Text("Aucun commentaire disponible."));
//   //   return StreamBuilder<QuerySnapshot>(
//   //     stream: FirebaseFirestore.instance
//   //         .collection('produits')
//   //         .doc(widget.produitId)
//   //         .collection('commentaires')
//   //         .orderBy('date', descending: true)
//   //         .snapshots(),
//   //     builder: (context, snapshot) {
//   //       if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//   //       final commentaires = snapshot.data!.docs;
//   //          // Gestion de la date immédiate si serveur pas encore renvoyé
//   //       // final dateString = (c['date'] != null && c['date'] is Timestamp)
//   //       //       ? getTimeAgo(c['date'])
//   //       //       : "À l'instant";

//   //       if (commentaires.isEmpty) return const Center(child: Text("Aucun commentaire"));

//   //       return ListView.separated(
//   //         shrinkWrap: true,
//   //         physics: const NeverScrollableScrollPhysics(),
//   //         itemCount: commentaires.length,
//   //         separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
//   //         itemBuilder: (context, index) {
//   //           final c = commentaires[index].data()! as Map<String, dynamic>;
//   //           final dateString = c['date'] != null ? getTimeAgo(c['date']) : "";

//   //           return ListTile(
//   //             onTap: () => setState(() => _replyToComment = {'userName': c['userName'], 'texte': c['texte']}),
//   //             leading: CircleAvatar(
//   //               radius: screenWidth * 0.06,
//   //               backgroundImage: (c['userPhoto'] != null && c['userPhoto'] != '') ? NetworkImage(c['userPhoto']) : null,
//   //               child: (c['userPhoto'] == null || c['userPhoto'] == '') ? const Icon(Icons.person, color: Colors.white) : null,
//   //               backgroundColor: Colors.green[200],
//   //             ),
//   //             title: Text(c['userName'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
//   //             subtitle: Column(
//   //               crossAxisAlignment: CrossAxisAlignment.start,
//   //               children: [
//   //                 if (c['replyTo'] != null)
//   //                   Text("↪ Réponse à ${c['replyTo']['userName']} : ${c['replyTo']['texte']}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
//   //                 Text(c['texte'] ?? '', style: const TextStyle(fontSize: 14)),
//   //                 const SizedBox(height: 4),
//   //                 Text(dateString, style: TextStyle(fontSize: 13, color: Colors.blue.shade300)),
//   //               ],
//   //             ),
//   //           );
//   //         },
//   //       );
//   //     },
//   //   );
//   // }

//   Widget _buildCommentInput(double screenWidth) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (_replyToComment != null)
//           Container(
//             color: Colors.grey.shade200,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     "Répondre à ${_replyToComment!['userName']} : ${_replyToComment!['texte']}",
//                     style: const TextStyle(fontStyle: FontStyle.italic),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.close),
//                   onPressed: () => setState(() => _replyToComment = null),
//                 ),
//               ],
//             ),
//           ),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 5, offset: const Offset(0, -2))],
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   controller: _commentController,
//                   decoration: InputDecoration(
//                     hintText: "Ajouter un commentaire...",
//                     filled: true,
//                     fillColor: Colors.grey.shade100,
//                     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               InkWell(
//                 onTap: _addComment,
//                 borderRadius: BorderRadius.circular(30),
//                 child: Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
//                   child: const Icon(Icons.send, color: Colors.white),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(title: Text(p['nom'] ?? 'Détails'), backgroundColor: Colors.green[700]),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 8),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSellerInfo(screenWidth),
//               const SizedBox(height: 8),
//               _buildImages(screenWidth),
//               _buildDescription(screenWidth),
//               const Divider(height: 1),
//               const SizedBox(height: 12),
//               const Text("Commentaires", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
//               const SizedBox(height: 8),
//               _buildCommentsList(screenWidth),
//               const SizedBox(height: 80),
//             ],
//           ),
//         ),
//       ),
//       bottomSheet: _buildCommentInput(screenWidth),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId;

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// // Fonction pour afficher "il y a X"
// String getTimeAgo(Timestamp timestamp) {
//   final date = timestamp.toDate();
//   final now = DateTime.now();
//   final difference = now.difference(date);

//   if (difference.inMinutes < 1) return "À l'instant";
//   if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
//   if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
//   if (difference.inDays == 1) return "Hier";
//   return "Il y a ${difference.inDays} jours";
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();
//   Map<String, dynamic>? _replyToComment; // 🔹 pour stocker le commentaire parent

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
//       );
//       return;
//     }

//     final userDoc = await FirebaseFirestore.instance
//         .collection('utilisateurs')
//         .doc(user.uid)
//         .get();
//     final displayName = userDoc['nom'] ?? user.displayName ?? 'Utilisateur';
//     final photoUrl = userDoc['photo'] ?? user.photoURL ?? '';
//     final userId = user.uid;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//       'userId': userId,
//       'userName': displayName,
//       'userPhoto': photoUrl,
//       'replyTo': _replyToComment, // 🔹 on ajoute la référence du parent
//     });

//     _commentController.clear();
//     setState(() => _replyToComment = null);
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 14,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildImages() {
//     if (widget.images.isEmpty) {
//       return const SizedBox.shrink();
//     }
//     return SizedBox(
//       height: 260,
//       child: PageView(
//         children: widget.images
//             .map((img) => ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(img, fit: BoxFit.cover),
//                 ))
//             .toList(),
//       ),
//     );
//   }

//   Widget _buildDescription() {
//     final p = widget.produit;
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         p['description'] ?? '',
//         style:
//             const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   Widget _buildCommentsList() {
//     if (widget.produitId == null) {
//       return const Center(child: Text("Aucun commentaire disponible."));
//     }

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(widget.produitId)
//           .collection('commentaires')
//           .orderBy('date', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final commentaires = snapshot.data!.docs;

//         if (commentaires.isEmpty) {
//           return const Center(child: Text("Aucun commentaire"));
//         }

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           separatorBuilder: (_, __) =>
//               const Divider(height: 1, color: Colors.grey),
//           itemBuilder: (context, index) {
//             final c = commentaires[index].data()! as Map<String, dynamic>;
//             final dateString =
//                 c['date'] != null ? getTimeAgo(c['date']) : "";

//             return ListTile(
//               onTap: () {
//                 setState(() {
//                   _replyToComment = {
//                     'userName': c['userName'],
//                     'texte': c['texte'],
//                   };
//                 });
//               },
//               leading: CircleAvatar(
//                 radius: 22,
//                 backgroundImage: (c['userPhoto'] != null &&
//                         c['userPhoto'] != '')
//                     ? NetworkImage(c['userPhoto'])
//                     : null,
//                 child: (c['userPhoto'] == null || c['userPhoto'] == '')
//                     ? const Icon(Icons.person, color: Colors.white)
//                     : null,
//                 backgroundColor: Colors.green[200],
//               ),
//               title: Text(
//                 c['userName'] ?? 'Anonyme',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                   color: Colors.black87,
//                 ),
//               ),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (c['replyTo'] != null) // 🔹 affiche la référence au parent
//                     Text(
//                       "↪ Réponse à ${c['replyTo']['userName']} : ${c['replyTo']['texte']}",
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                     ),
//                   Text(
//                     c['texte'] ?? '',
//                     style: const TextStyle(fontSize: 14),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     dateString,
//                     style: TextStyle(
//                         fontSize: 13, color: Colors.blue.shade300),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCommentInput() {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         if (_replyToComment != null)
//           Container(
//             color: Colors.grey.shade200,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     "Répondre à ${_replyToComment!['userName']} : ${_replyToComment!['texte']}",
//                     style: const TextStyle(fontStyle: FontStyle.italic),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.close),
//                   onPressed: () {
//                     setState(() => _replyToComment = null);
//                   },
//                 )
//               ],
//             ),
//           ),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.shade300,
//                 blurRadius: 5,
//                 offset: const Offset(0, -2),
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Expanded(
//                 child: TextField(
//                   controller: _commentController,
//                   decoration: InputDecoration(
//                     hintText: "Ajouter un commentaire...",
//                     filled: true,
//                     fillColor: Colors.grey.shade100,
//                     contentPadding:
//                         const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(25),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               InkWell(
//                 onTap: _addComment,
//                 borderRadius: BorderRadius.circular(30),
//                 child: Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: const BoxDecoration(
//                     color: Colors.green,
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.send, color: Colors.white),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 8),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSellerInfo(),
//               const SizedBox(height: 8),
//               _buildImages(),
//               _buildDescription(),
//               const Divider(height: 1),
//               const SizedBox(height: 12),
//               const Text(
//                 "Commentaires",
//                 style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87),
//               ),
//               const SizedBox(height: 8),
//               _buildCommentsList(),
//               const SizedBox(height: 80),
//             ],
//           ),
//         ),
//       ),
//       bottomSheet: _buildCommentInput(),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId;

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// // Fonction pour afficher "il y a X"
// String getTimeAgo(Timestamp timestamp) {
//   final date = timestamp.toDate();
//   final now = DateTime.now();
//   final difference = now.difference(date);

//   if (difference.inMinutes < 1) return "À l'instant";
//   if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
//   if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
//   if (difference.inDays == 1) return "Hier";
//   return "Il y a ${difference.inDays} jours";
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
//       );
//       return;
//     }

//     final userDoc = await FirebaseFirestore.instance
//         .collection('utilisateurs')
//         .doc(user.uid)
//         .get();
//     final displayName = userDoc['nom'] ?? user.displayName ?? 'Utilisateur';
//     final photoUrl = userDoc['photo'] ?? user.photoURL ?? '';
//     final userId = user.uid;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//       'userId': userId,
//       'userName': displayName,
//       'userPhoto': photoUrl,
//     });

//     _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 14,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildImages() {
//     if (widget.images.isEmpty) {
//       return const SizedBox.shrink();
//     }
//     return SizedBox(
//       height: 260,
//       child: PageView(
//         children: widget.images
//             .map((img) => ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(img, fit: BoxFit.cover),
//                 ))
//             .toList(),
//       ),
//     );
//   }

//   Widget _buildDescription() {
//     final p = widget.produit;
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         p['description'] ?? '',
//         style:
//             const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   Widget _buildCommentsList() {
//     if (widget.produitId == null) {
//       return const Center(child: Text("Aucun commentaire disponible."));
//     }

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(widget.produitId)
//           .collection('commentaires')
//           .orderBy('date', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final commentaires = snapshot.data!.docs;

//         if (commentaires.isEmpty) {
//           return const Center(child: Text("Aucun commentaire"));
//         }

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           separatorBuilder: (_, __) =>
//               const Divider(height: 1, color: Colors.grey),
//           itemBuilder: (context, index) {
//             final c = commentaires[index].data()! as Map<String, dynamic>;
//             final dateString =
//                 c['date'] != null ? getTimeAgo(c['date']) : "";

//             return ListTile(
//               leading: CircleAvatar(
//                 radius: 22,
//                 backgroundImage: (c['userPhoto'] != null &&
//                         c['userPhoto'] != '')
//                     ? NetworkImage(c['userPhoto'])
//                     : null,
//                 child: (c['userPhoto'] == null || c['userPhoto'] == '')
//                     ? const Icon(Icons.person, color: Colors.white)
//                     : null,
//                 backgroundColor: Colors.green[200],
//               ),
//               title: Text(
//                 c['userName'] ?? 'Anonyme',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                   color: Colors.black87,
//                 ),
//               ),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     c['texte'] ?? '',
//                     style: const TextStyle(fontSize: 14),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     dateString,
//                     style: TextStyle(
//                         fontSize: 13, color: Colors.blue.shade300), // plus de const ici
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCommentInput() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.shade300,
//             blurRadius: 5,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _commentController,
//               decoration: InputDecoration(
//                 hintText: "Ajouter un commentaire...",
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(25),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           InkWell(
//             onTap: _addComment,
//             borderRadius: BorderRadius.circular(30),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: const BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.send, color: Colors.white),
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 8),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSellerInfo(),
//               const SizedBox(height: 8),
//               _buildImages(),
//               _buildDescription(),
//               const Divider(height: 1),
//               const SizedBox(height: 12),
//               const Text(
//                 "Commentaires",
//                 style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87),
//               ),
//               const SizedBox(height: 8),
//               _buildCommentsList(),
//               const SizedBox(height: 80),
//             ],
//           ),
//         ),
//       ),
//       bottomSheet: _buildCommentInput(),
//     );
//   }
// }




// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId;


//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }
// String getTimeAgo(Timestamp timestamp) {
//   final date = timestamp.toDate();
//   final now = DateTime.now();
//   final difference = now.difference(date);

//   if (difference.inMinutes < 1) return "À l'instant";
//   if (difference.inMinutes < 60) return "Il y a ${difference.inMinutes} min";
//   if (difference.inHours < 24) return "Il y a ${difference.inHours} h";
//   if (difference.inDays == 1) return "Hier";
//   return "Il y a ${difference.inDays} jours";
// }


// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
//       );
//       return;
//     }
    

//     final userDoc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();
//     final displayName = userDoc['nom'] ?? user.displayName ?? 'Utilisateur';
//     final photoUrl = userDoc['photo'] ?? user.photoURL ?? '';
//     final userId = user.uid; // tu conserves ça pour l'ID

//     // final displayName = user.displayName ?? 'Utilisateur';
//     // final userId = user.uid;
//     // final photoUrl = user.photoURL ?? '';

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//       'userId': userId,
//       'userName': displayName,
//       'userPhoto': photoUrl,
//     });

//     _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 14,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildImages() {
//     if (widget.images.isEmpty) {
//       return const SizedBox.shrink();
//     }
//     return SizedBox(
//       height: 260,
//       child: PageView(
//         children: widget.images
//             .map((img) => ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(img, fit: BoxFit.cover),
//                 ))
//             .toList(),
//       ),
//     );
//   }

//   Widget _buildDescription() {
//     final p = widget.produit;
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         p['description'] ?? '',
//         style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   Widget _buildCommentsList() {
//     if (widget.produitId == null) {
//       return const Center(child: Text("Aucun commentaire disponible."));
//     }

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(widget.produitId)
//           .collection('commentaires')
//           .orderBy('date', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final commentaires = snapshot.data!.docs;

//         if (commentaires.isEmpty) {
//           return const Center(child: Text("Aucun commentaire"));
//         }

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
//           itemBuilder: (context, index) {
//             final c = commentaires[index].data()! as Map<String, dynamic>;
//             final dateString = c['date'] != null ? getTimeAgo(c['date']) : "";

//             // final date = c['date'] != null ? c['date'].toDate() : null;
//             // final dateString = date != null
//             //     ? "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}"
//             //     : "";

//             return ListTile(
//               leading: CircleAvatar(
//                 radius: 22,
//                 backgroundImage: (c['userPhoto'] != null && c['userPhoto'] != '')
//                     ? NetworkImage(c['userPhoto'])
//                     : null,
//                 child: (c['userPhoto'] == null || c['userPhoto'] == '')
//                     ? const Icon(Icons.person, color: Colors.white)
//                     : null,
//                 backgroundColor: Colors.green[200],
//               ),
//               title: Text(
//                 c['userName'] ?? 'Anonyme',
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                   color: Colors.black87,
//                 ),
//               ),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     c['texte'] ?? '',
//                     style: const TextStyle(fontSize: 14),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     dateString,
//                      style:  TextStyle(fontSize: 13, color: Colors.blue.shade300),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCommentInput() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.shade300,
//             blurRadius: 5,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _commentController,
//               decoration: InputDecoration(
//                 hintText: "Ajouter un commentaire...",
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(25),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           InkWell(
//             onTap: _addComment,
//             borderRadius: BorderRadius.circular(30),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: const BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.send, color: Colors.white),
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildSellerInfo(),
//             _buildImages(),
//             _buildDescription(),
//             const Divider(height: 1),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 8),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 12),
//                     const Text(
//                       "Commentaires",
//                       style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87),
//                     ),
//                     const SizedBox(height: 8),
//                     _buildCommentsList(),
//                     const SizedBox(height: 80),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomSheet: _buildCommentInput(),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId; // Peut être null

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
//       );
//       return;
//     }

//     final displayName = user.displayName ?? 'Utilisateur';
//     final userId = user.uid;
//     final photoUrl = user.photoURL ?? ''; // ✅ Récupération photo

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//       'userId': userId,
//       'userName': displayName,
//       'userPhoto': photoUrl, // ✅ Stockage photo
//     });

//     _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 14,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildImages() {
//     if (widget.images.isEmpty) {
//       return const SizedBox.shrink();
//     }
//     return SizedBox(
//       height: 260,
//       child: PageView(
//         children: widget.images
//             .map((img) => ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(img, fit: BoxFit.cover),
//                 ))
//             .toList(),
//       ),
//     );
//   }

//   Widget _buildDescription() {
//     final p = widget.produit;
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         p['description'] ?? '',
//         style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   Widget _buildCommentsList() {
//     if (widget.produitId == null) {
//       return const Center(child: Text("Aucun commentaire disponible."));
//     }

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(widget.produitId)
//           .collection('commentaires')
//           .orderBy('date', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final commentaires = snapshot.data!.docs;

//         if (commentaires.isEmpty) {
//           return const Center(child: Text("Aucun commentaire"));
//         }

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
//           itemBuilder: (context, index) {
//             final c = commentaires[index].data()! as Map<String, dynamic>;
//             final date = c['date'] != null ? c['date'].toDate() : null;
//             final dateString = date != null
//                 ? "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}"
//                 : "";

//             return ListTile(
//               leading: CircleAvatar(
//                 backgroundImage: (c['userPhoto'] != null && c['userPhoto'] != '')
//                     ? NetworkImage(c['userPhoto'])
//                     : null,
//                 child: (c['userPhoto'] == null || c['userPhoto'] == '')
//                     ? const Icon(Icons.person, color: Colors.white)
//                     : null,
//                 backgroundColor: Colors.green[200],
//               ),
//               title: Text(
//                 c['texte'] ?? '',
//                 style: const TextStyle(fontSize: 15),
//               ),
//               subtitle: Text(
//                 c['userName'] ?? 'Anonyme',
//                 style: const TextStyle(
//                     fontWeight: FontWeight.bold, color: Colors.black87),
//               ),
//               trailing: Text(
//                 dateString,
//                 style: const TextStyle(fontSize: 11, color: Colors.grey),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCommentInput() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.shade300,
//             blurRadius: 5,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _commentController,
//               decoration: InputDecoration(
//                 hintText: "Ajouter un commentaire...",
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(25),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           InkWell(
//             onTap: _addComment,
//             borderRadius: BorderRadius.circular(30),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: const BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.send, color: Colors.white),
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildSellerInfo(),
//             _buildImages(),
//             _buildDescription(),
//             const Divider(height: 1),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 8),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 12),
//                     const Text(
//                       "Commentaires",
//                       style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87),
//                     ),
//                     const SizedBox(height: 8),
//                     _buildCommentsList(),
//                     const SizedBox(height: 80), // Pour laisser de la place à l'input
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomSheet: _buildCommentInput(),
//     );
//   }
// }




// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId; // Peut être null

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     final user = FirebaseAuth.instance.currentUser;

//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Veuillez vous connecter pour commenter.")),
//       );
//       return;
//     }

//     final displayName = user.displayName ?? 'Utilisateur';
//     final userId = user.uid;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//       'userId': userId,
//       'userName': displayName,
//     });

//     _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 14,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   Widget _buildImages() {
//     if (widget.images.isEmpty) {
//       return const SizedBox.shrink();
//     }
//     return SizedBox(
//       height: 260,
//       child: PageView(
//         children: widget.images
//             .map((img) => ClipRRect(
//                   borderRadius: BorderRadius.circular(12),
//                   child: Image.network(img, fit: BoxFit.cover),
//                 ))
//             .toList(),
//       ),
//     );
//   }

//   Widget _buildDescription() {
//     final p = widget.produit;
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         p['description'] ?? '',
//         style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   Widget _buildCommentsList() {
//     if (widget.produitId == null) {
//       return const Center(child: Text("Aucun commentaire disponible."));
//     }

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(widget.produitId)
//           .collection('commentaires')
//           .orderBy('date', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) {
//           return const Center(child: CircularProgressIndicator());
//         }

//         final commentaires = snapshot.data!.docs;

//         if (commentaires.isEmpty) {
//           return const Center(child: Text("Aucun commentaire"));
//         }

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
//           itemBuilder: (context, index) {
//             final c = commentaires[index].data()! as Map<String, dynamic>;
//             final date = c['date'] != null ? c['date'].toDate() : null;
//             final dateString = date != null
//                 ? "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}"
//                 : "";

//             return ListTile(
//               leading: const Icon(Icons.comment, color: Colors.green),
//               title: Text(
//                 c['texte'] ?? '',
//                 style: const TextStyle(fontSize: 15),
//               ),
//               subtitle: Text(
//                 c['userName'] ?? 'Anonyme',
//                 style: const TextStyle(
//                     fontWeight: FontWeight.bold, color: Colors.black87),
//               ),
//               trailing: Text(
//                 dateString,
//                 style: const TextStyle(fontSize: 11, color: Colors.grey),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildCommentInput() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.shade300,
//             blurRadius: 5,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: _commentController,
//               decoration: InputDecoration(
//                 hintText: "Ajouter un commentaire...",
//                 filled: true,
//                 fillColor: Colors.grey.shade100,
//                 contentPadding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(25),
//                   borderSide: BorderSide.none,
//                 ),
//               ),
//             ),
//           ),
//           const SizedBox(width: 8),
//           InkWell(
//             onTap: _addComment,
//             borderRadius: BorderRadius.circular(30),
//             child: Container(
//               padding: const EdgeInsets.all(10),
//               decoration: const BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//               ),
//               child: const Icon(Icons.send, color: Colors.white),
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildSellerInfo(),
//             _buildImages(),
//             _buildDescription(),
//             const Divider(height: 1),
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 8),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 12),
//                     const Text(
//                       "Commentaires",
//                       style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87),
//                     ),
//                     const SizedBox(height: 8),
//                     _buildCommentsList(),
//                     const SizedBox(height: 80), // Pour laisser de la place à l'input
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomSheet: _buildCommentInput(),
//     );
//   }
// }




// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId; // Peut être null

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//   if (texte.isEmpty || widget.produitId == null) return;

//   final user = FirebaseAuth.instance.currentUser;

//   if (user == null) {
//     // Pas connecté, tu peux gérer ça (alerte par exemple)
//     return;
//   }

//   final displayName = user.displayName ?? 'Utilisateur'; // ou autre fallback
//   final userId = user.uid;

//   await FirebaseFirestore.instance
//       .collection('produits')
//       .doc(widget.produitId)
//       .collection('commentaires')
//       .add({
//     'texte': texte,
//     'date': FieldValue.serverTimestamp(),
//     'userId': userId,
//     'userName': displayName,
//   });

//   _commentController.clear();
//     // final texte = _commentController.text.trim();
//     // if (texte.isEmpty || widget.produitId == null) return;

//     // await FirebaseFirestore.instance
//     //     .collection('produits')
//     //     .doc(widget.produitId)
//     //     .collection('commentaires')
//     //     .add({
//     //   'texte': texte,
//     //   'date': FieldValue.serverTimestamp(),
//     // });

//     // _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(10),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 25,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white)
//                 : null,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 13,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             _buildSellerInfo(),

//             // Images
//             if (widget.images.isNotEmpty)
//               SizedBox(
//                 height: 250,
//                 child: PageView(
//                   children: widget.images
//                       .map((img) => Image.network(img, fit: BoxFit.cover))
//                       .toList(),
//                 ),
//               ),

//             // Description
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Text(p['description'] ?? ''),
//             ),

//             const Divider(),

//             // Expanded pour la partie commentaires et input
//             if (widget.produitId != null)
//               Expanded(
//                 child: Column(
//                   children: [
//                     // Liste des commentaires (scrollable)
//                     Expanded(
//                       child: StreamBuilder<QuerySnapshot>(
//                         stream: FirebaseFirestore.instance
//                             .collection('produits')
//                             .doc(widget.produitId)
//                             .collection('commentaires')
//                             .orderBy('date', descending: true)
//                             .snapshots(),
//                         builder: (context, snapshot) {
//                           if (!snapshot.hasData) {
//                             return const Center(
//                                 child: CircularProgressIndicator());
//                           }

//                           final commentaires = snapshot.data!.docs;

//                           if (commentaires.isEmpty) {
//                             return const Center(child: Text("Aucun commentaire"));
//                           }

//                           return ListView.builder(
//                             itemCount: commentaires.length,
//                             itemBuilder: (context, index) {
//                               final c = commentaires[index].data()
//                                   as Map<String, dynamic>;
//                               return ListTile(
//                                   leading: const Icon(Icons.comment, color: Colors.green),
//                                       title: Text(c['texte'] ?? ''),
//                                       subtitle: Text(
//                                         c['userName'] != null ? c['userName'] : 'Anonyme',
//                                         style: const TextStyle(fontWeight: FontWeight.bold),
//                                       ),
//                                       trailing: Text(
//                                         c['date'] != null ? c['date'].toDate().toString() : '',
//                                         style: const TextStyle(fontSize: 12, color: Colors.grey),
//                                       ),
//                                                                     // leading:
//                                 //     const Icon(Icons.comment, color: Colors.green),
//                                 // title: Text(c['texte'] ?? ''),
//                                 // subtitle: Text(
//                                 //   c['date'] != null
//                                 //       ? c['date'].toDate().toString()
//                                 //       : '',
//                                 // ),
//                               );
//                             },
//                           );
//                         },
//                       ),
//                     ),

//                     // Input commentaire
//                     Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: TextField(
//                               controller: _commentController,
//                               decoration: const InputDecoration(
//                                 hintText: "Ajouter un commentaire...",
//                                 filled: true,
//                                 fillColor: Colors.white,
//                                 border: OutlineInputBorder(),
//                               ),
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.send, color: Colors.green),
//                             onPressed: _addComment,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }





// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String? produitId; // Peut être null

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty || widget.produitId == null) return;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//     });

//     _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(10),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 25,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white)
//                 : null,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 13,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: Column(
//         children: [
//           _buildSellerInfo(),

//           // Images
//           if (widget.images.isNotEmpty)
//             SizedBox(
//               height: 250,
//               child: PageView(
//                 children: widget.images
//                     .map((img) => Image.network(img, fit: BoxFit.cover))
//                     .toList(),
//               ),
//             ),

//           // Description
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Text(p['description'] ?? ''),
//           ),

//           const Divider(),

//           // Commentaires (seulement si produitId fourni)
//           if (widget.produitId != null)
//             Expanded(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('produits')
//                     .doc(widget.produitId)
//                     .collection('commentaires')
//                     .orderBy('date', descending: true)
//                     .snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) {
//                     return const Center(child: CircularProgressIndicator());
//                   }

//                   final commentaires = snapshot.data!.docs;

//                   if (commentaires.isEmpty) {
//                     return const Center(child: Text("Aucun commentaire"));
//                   }

//                   return ListView.builder(
//                     itemCount: commentaires.length,
//                     itemBuilder: (context, index) {
//                       final c =
//                           commentaires[index].data() as Map<String, dynamic>;
//                       return ListTile(
//                         leading: const Icon(Icons.comment, color: Colors.green),
//                         title: Text(c['texte'] ?? ''),
//                         subtitle: Text(
//                           c['date'] != null
//                               ? c['date'].toDate().toString()
//                               : '',
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),

//           // Ajouter un commentaire (seulement si produitId fourni)
//           if (widget.produitId != null)
//             Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: TextField(
//                       controller: _commentController,
//                       decoration: const InputDecoration(
//                         hintText: "Ajouter un commentaire...",
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(),
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.send, color: Colors.green),
//                     onPressed: _addComment,
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:url_launcher/url_launcher.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;
//   final String produitId;

//   ProductDetailPage({
//     required this.produit,
//     required this.images,
//     required this.produitId,
//   });

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty) return;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'date': FieldValue.serverTimestamp(),
//     });

//     _commentController.clear();
//   }

//   Widget _buildSellerInfo() {
//     final p = widget.produit;

//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(10),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 25,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (p['photoUrl'] != null && p['photoUrl'] != '')
//                 ? NetworkImage(p['photoUrl'])
//                 : null,
//             child: (p['photoUrl'] == null || p['photoUrl'] == '')
//                 ? const Icon(Icons.person, color: Colors.white)
//                 : null,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = p['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     p['vendeurWhatsApp'] != null &&
//                             p['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${p['vendeurWhatsApp']}"
//                         : "WhatsApp : Non renseigné",
//                     style: const TextStyle(
//                       fontSize: 13,
//                       color: Colors.blueAccent,
//                       decoration: TextDecoration.underline,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final p = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(p['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: Column(
//         children: [
//           _buildSellerInfo(),

//           // Images
//           if (widget.images.isNotEmpty)
//             SizedBox(
//               height: 250,
//               child: PageView(
//                 children: widget.images
//                     .map((img) => Image.network(img, fit: BoxFit.cover))
//                     .toList(),
//               ),
//             ),

//           // Description
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Text(p['description'] ?? ''),
//           ),

//           const Divider(),

//           // Commentaires
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('produits')
//                   .doc(widget.produitId)
//                   .collection('commentaires')
//                   .orderBy('date', descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final commentaires = snapshot.data!.docs;

//                 if (commentaires.isEmpty) {
//                   return const Center(child: Text("Aucun commentaire"));
//                 }

//                 return ListView.builder(
//                   itemCount: commentaires.length,
//                   itemBuilder: (context, index) {
//                     final c =
//                         commentaires[index].data() as Map<String, dynamic>;
//                     return ListTile(
//                       leading: const Icon(Icons.comment, color: Colors.green),
//                       title: Text(c['texte'] ?? ''),
//                       subtitle: Text(
//                         c['date'] != null
//                             ? c['date'].toDate().toString()
//                             : '',
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),

//           // Ajouter un commentaire
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _commentController,
//                     decoration: const InputDecoration(
//                       hintText: "Ajouter un commentaire...",
//                       filled: true,
//                       fillColor: Colors.white,
//                       border: OutlineInputBorder(),
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.send, color: Colors.green),
//                   onPressed: _addComment,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ProductDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;

//   ProductDetailPage({required this.produit, required this.images});

//   @override
//   _ProductDetailPageState createState() => _ProductDetailPageState();
// }

// class _ProductDetailPageState extends State<ProductDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     if (_commentController.text.trim().isEmpty) return;

//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(widget.produit['id'])
//         .collection('commentaires')
//         .add({
//       'texte': _commentController.text.trim(),
//       'date': FieldValue.serverTimestamp(),
//     });

//     _commentController.clear();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final produitId = widget.produit['id'];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.produit['nom'] ?? 'Détails'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: Column(
//         children: [
//           // Images
//           if (widget.images.isNotEmpty)
//             SizedBox(
//               height: 250,
//               child: PageView(
//                 children: widget.images
//                     .map((img) => Image.network(img, fit: BoxFit.cover))
//                     .toList(),
//               ),
//             ),

//           // Infos produit
//           Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Text(widget.produit['description'] ?? ''),
//           ),

//           const Divider(),

//           // Commentaires
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('produits')
//                   .doc(produitId)
//                   .collection('commentaires')
//                   .orderBy('date', descending: true)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }

//                 final commentaires = snapshot.data!.docs;

//                 if (commentaires.isEmpty) {
//                   return const Center(child: Text("Aucun commentaire"));
//                 }

//                 return ListView.builder(
//                   itemCount: commentaires.length,
//                   itemBuilder: (context, index) {
//                     final c = commentaires[index].data() as Map<String, dynamic>;
//                     return ListTile(
//                       leading: const Icon(Icons.comment, color: Colors.green),
//                       title: Text(c['texte'] ?? ''),
//                       subtitle: Text(c['date'] != null
//                           ? c['date'].toDate().toString()
//                           : ''),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),

//           // Champ ajout commentaire
//           Padding(
//             padding: const EdgeInsets.all(8.0),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: TextField(
//                     controller: _commentController,
//                     decoration:
//                         const InputDecoration(hintText: "Ajouter un commentaire..."),
//                   ),
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.send, color: Colors.green),
//                   onPressed: _addComment,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
