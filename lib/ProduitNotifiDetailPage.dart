import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class ProduitNotifiDetailPage extends StatefulWidget {
  final Map<String, dynamic> produit;
  final String? produitId;

  const ProduitNotifiDetailPage({Key? key, required this.produit, this.produitId}) : super(key: key);

  @override
  _ProduitNotifiDetailPageState createState() => _ProduitNotifiDetailPageState();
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

class _ProduitNotifiDetailPageState extends State<ProduitNotifiDetailPage> {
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
                Text(
                  p['vendeurNom'] ?? 'Anonyme',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                ),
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
    final images = widget.produit['imagesUrls'] as List<dynamic>? ?? [];
    if (images.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: screenWidth * 0.7,
      child: PageView(
        children: images.map((img) => ClipRRect(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p['nom'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(p['categorie'] ?? '', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          const SizedBox(height: 8),
          Text('${p['prix'] ?? 0} FCFA', style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(p['description'] ?? '', style: const TextStyle(fontSize: 16)),
        ],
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
            final dateString = (c['date'] != null && c['date'] is Timestamp)
                ? getTimeAgo(c['date'])
                : "À l'instant";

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
                    Text(
                      "↪ Réponse à ${c['replyTo']['userName']} : ${c['replyTo']['texte']}",
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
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
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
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
      appBar: AppBar(
        title: Text(p['nom'] ?? 'Détails'),
        backgroundColor: Colors.green[700],
      ),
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
              const Text(
                "Commentaires",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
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
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:url_launcher/url_launcher.dart';

// class ProduitNotifiDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final String? produitId;

//   const ProduitNotifiDetailPage({Key? key, required this.produit, this.produitId}) : super(key: key);

//   @override
//   _ProduitNotifiDetailPageState createState() => _ProduitNotifiDetailPageState();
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

// class _ProduitNotifiDetailPageState extends State<ProduitNotifiDetailPage> {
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
//                 Text(
//                   p['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
//                 ),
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
//     final images = widget.produit['imagesUrls'] as List<dynamic>? ?? [];
//     if (images.isEmpty) return const SizedBox.shrink();

//     return SizedBox(
//       height: screenWidth * 0.7,
//       child: PageView(
//         children: images.map((img) => ClipRRect(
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
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(p['nom'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 8),
//           Text(p['categorie'] ?? '', style: TextStyle(fontSize: 16, color: Colors.grey[700])),
//           const SizedBox(height: 8),
//           Text('${p['prix'] ?? 0} FCFA', style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 12),
//           Text(p['description'] ?? '', style: const TextStyle(fontSize: 16)),
//         ],
//       ),
//     );
//   }

//   Widget _buildCommentsList(double screenWidth) {
//     if (widget.produitId == null) return const Center(child: Text("Aucun commentaire disponible."));

//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(widget.produitId)
//           .collection('commentaires')
//           .orderBy('date', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

//         final commentaires = snapshot.data!.docs;
//         if (commentaires.isEmpty) return const Center(child: Text("Aucun commentaire"));

//         return ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           separatorBuilder: (_, __) => const Divider(height: 1, color: Colors.grey),
//           itemBuilder: (context, index) {
//             final c = commentaires[index].data()! as Map<String, dynamic>;
//             final dateString = c['date'] != null ? getTimeAgo(c['date']) : "";

//             return ListTile(
//               onTap: () => setState(() => _replyToComment = {'userName': c['userName'], 'texte': c['texte']}),
//               leading: CircleAvatar(
//                 radius: screenWidth * 0.06,
//                 backgroundImage: (c['userPhoto'] != null && c['userPhoto'] != '') ? NetworkImage(c['userPhoto']) : null,
//                 child: (c['userPhoto'] == null || c['userPhoto'] == '') ? const Icon(Icons.person, color: Colors.white) : null,
//                 backgroundColor: Colors.green[200],
//               ),
//               title: Text(c['userName'] ?? 'Anonyme', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
//               subtitle: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (c['replyTo'] != null)
//                     Text(
//                       "↪ Réponse à ${c['replyTo']['userName']} : ${c['replyTo']['texte']}",
//                       style: const TextStyle(fontSize: 12, color: Colors.grey),
//                     ),
//                   Text(c['texte'] ?? '', style: const TextStyle(fontSize: 14)),
//                   const SizedBox(height: 4),
//                   Text(dateString, style: TextStyle(fontSize: 13, color: Colors.blue.shade300)),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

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
//               _buildSellerInfo(screenWidth),
//               const SizedBox(height: 8),
//               _buildImages(screenWidth),
//               _buildDescription(screenWidth),
//               const Divider(height: 1),
//               const SizedBox(height: 12),
//               const Text(
//                 "Commentaires",
//                 style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
//               ),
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
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:url_launcher/url_launcher.dart';

// class ProduitNotifiDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;
//   final String? produitId;

//   const ProduitNotifiDetailPage({Key? key, required this.produit, this.produitId}) : super(key: key);

//   @override
//   _ProduitNotifiDetailPageState createState() => _ProduitNotifiDetailPageState();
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

// class _ProduitNotifiDetailPageState extends State<ProduitNotifiDetailPage> {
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
//       'replyTo': _replyToComment,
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
//     final images = widget.produit['imagesUrls'] as List<dynamic>? ?? [];
//     if (images.isEmpty) return const SizedBox.shrink();

//     return SizedBox(
//       height: 260,
//       child: PageView(
//         children: images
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
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             p['nom'] ?? '',
//             style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             p['categorie'] ?? '',
//             style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             '${p['prix'] ?? 0} FCFA',
//             style: const TextStyle(
//                 fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             p['description'] ?? '',
//             style: const TextStyle(fontSize: 16),
//           ),
//         ],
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
//                   if (c['replyTo'] != null)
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

// class ProduitNotifiDetailPage extends StatefulWidget {
//   final Map<String, dynamic> produit;

//   const ProduitNotifiDetailPage({Key? key, required this.produit}) : super(key: key);

//   @override
//   _ProduitNotifiDetailPageState createState() => _ProduitNotifiDetailPageState();
// }

// class _ProduitNotifiDetailPageState extends State<ProduitNotifiDetailPage> {
//   final TextEditingController _commentController = TextEditingController();

//   void _addComment() async {
//     final texte = _commentController.text.trim();
//     if (texte.isEmpty) return;

//     final produitId = widget.produit['id'];
//     await FirebaseFirestore.instance
//         .collection('produits')
//         .doc(produitId)
//         .collection('commentaires')
//         .add({
//       'texte': texte,
//       'nomUtilisateur': 'Utilisateur', // Remplace par le nom réel si tu as l'auth
//       'photoUrl': null, // Ou ton URL de profil
//       'dateAjout': Timestamp.now(),
//     });

//     _commentController.clear();
//   }

//   Widget _buildImages() {
//     final images = widget.produit['imagesUrls'] as List<dynamic>? ?? [];
//     if (images.isEmpty) return const SizedBox();

//     return SizedBox(
//       height: 200,
//       child: ListView.builder(
//         scrollDirection: Axis.horizontal,
//         itemCount: images.length,
//         itemBuilder: (context, i) => Padding(
//           padding: const EdgeInsets.all(4.0),
//           child: Image.network(
//             images[i],
//             width: 200,
//             fit: BoxFit.cover,
//             errorBuilder: (context, error, stackTrace) =>
//                 Container(
//                   width: 200,
//                   color: Colors.grey[300],
//                   child: const Icon(Icons.broken_image, size: 50),
//                 ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSellerInfo() {
//     final produit = widget.produit;
//     return Row(
//       children: [
//         CircleAvatar(
//           radius: 24,
//           backgroundImage: produit['photoUrl'] != null
//               ? NetworkImage(produit['photoUrl'])
//               : null,
//           child: produit['photoUrl'] == null ? const Icon(Icons.person) : null,
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Text(
//             'Publié par ${produit['vendeurNom'] ?? 'Vendeur'}',
//             style: const TextStyle(fontSize: 16),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDescription() {
//     final produit = widget.produit;
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const SizedBox(height: 12),
//         Text(
//           produit['nom'] ?? '',
//           style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           produit['categorie'] ?? '',
//           style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           '${produit['prix'] ?? 0} FCFA',
//           style: const TextStyle(
//               fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
//         ),
//         const SizedBox(height: 16),
//         Text(
//           produit['description'] ?? '',
//           style: const TextStyle(fontSize: 16),
//         ),
//       ],
//     );
//   }

//   Widget _buildCommentsList() {
//     final produitId = widget.produit['id'];
//     return StreamBuilder<QuerySnapshot>(
//       stream: FirebaseFirestore.instance
//           .collection('produits')
//           .doc(produitId)
//           .collection('commentaires')
//           .orderBy('dateAjout', descending: true)
//           .snapshots(),
//       builder: (context, snapshot) {
//         if (!snapshot.hasData) return const Text("Chargement...");
//         final commentaires = snapshot.data!.docs;
//         if (commentaires.isEmpty) return const Text("Aucun commentaire pour le moment");

//         return ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: commentaires.length,
//           itemBuilder: (context, i) {
//             final c = commentaires[i];
//             final date = (c['dateAjout'] as Timestamp?)?.toDate() ?? DateTime.now();
//             final dateString = "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}";

//             return ListTile(
//               leading: CircleAvatar(
//                 backgroundImage: c['photoUrl'] != null
//                     ? NetworkImage(c['photoUrl'])
//                     : null,
//                 child: c['photoUrl'] == null ? const Icon(Icons.person) : null,
//               ),
//               title: Text(c['nomUtilisateur'] ?? 'Utilisateur'),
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
//                     style: TextStyle(fontSize: 13, color: Colors.blue.shade300),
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
//     final produit = widget.produit;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(produit['nom'] ?? 'Détails'),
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
//                     fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
//               ),
//               const SizedBox(height: 8),
//               _buildCommentsList(),
//               const SizedBox(height: 80), // espace pour l'input
//             ],
//           ),
//         ),
//       ),
//       bottomSheet: _buildCommentInput(),
//     );
//   }
// }



// import 'package:flutter/material.dart';

// class ProduitNotifiDetailPage extends StatelessWidget {
//   final Map<String, dynamic> produit;

//   const ProduitNotifiDetailPage({Key? key, required this.produit}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final images = produit['imagesUrls'] as List<dynamic>? ?? [];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(produit['nom'] ?? 'Détail du produit'),
//         backgroundColor: Colors.green[700],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             if (images.isNotEmpty)
//               SizedBox(
//                 height: 200,
//                 child: ListView.builder(
//                   scrollDirection: Axis.horizontal,
//                   itemCount: images.length,
//                   itemBuilder: (context, i) => Padding(
//                     padding: const EdgeInsets.all(4.0),
//                     child: Image.network(
//                       images[i],
//                       width: 200,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) =>
//                           Container(
//                             width: 200,
//                             color: Colors.grey[300],
//                             child: const Icon(Icons.broken_image, size: 50),
//                           ),
//                     ),
//                   ),
//                 ),
//               ),
//             const SizedBox(height: 16),

//             // Nom du produit
//             Text(
//               produit['nom'] ?? '',
//               style: const TextStyle(
//                   fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 8),

//             // Catégorie
//             Text(
//               produit['categorie'] ?? '',
//               style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//             ),
//             const SizedBox(height: 8),

//             // Prix
//             Text(
//               '${produit['prix'] ?? 0} FCFA',
//               style: const TextStyle(
//                   fontSize: 18,
//                   color: Colors.green,
//                   fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),

//             // Description
//             Text(
//               produit['description'] ?? '',
//               style: const TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 16),

//             // Informations vendeur
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 24,
//                   backgroundImage: produit['photoUrl'] != null
//                       ? NetworkImage(produit['photoUrl'])
//                       : null,
//                   child: produit['photoUrl'] == null
//                       ? const Icon(Icons.person)
//                       : null,
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Text(
//                     'Publié par ${produit['vendeurNom'] ?? 'Vendeur'}',
//                     style: const TextStyle(fontSize: 16),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
