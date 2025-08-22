import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class SimpleProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> produit;
  final List<String> images;

  SimpleProductDetailPage({
    required this.produit,
    required this.images,
  });

  @override
  _SimpleProductDetailPageState createState() => _SimpleProductDetailPageState();
}

class _SimpleProductDetailPageState extends State<SimpleProductDetailPage> {
  String vendeurNom = 'Anonyme';
  String vendeurWhatsApp = '';
  String vendeurPhoto = '';

  @override
  void initState() {
    super.initState();
    _loadVendeurInfo();
  }

  Future<void> _loadVendeurInfo() async {
    final auteurId = widget.produit['auteurId'];
    if (auteurId != null) {
      final doc = await FirebaseFirestore.instance.collection('utilisateurs').doc(auteurId).get();
      setState(() {
        vendeurNom = doc['nom'] ?? 'Anonyme';
        vendeurWhatsApp = doc['whatsapp'] ?? '';
        vendeurPhoto = doc['photo'] ?? '';
      });
    }
  }

  Widget _buildSellerInfo() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.green[200],
            backgroundImage: (vendeurPhoto.isNotEmpty) ? NetworkImage(vendeurPhoto) : null,
            child: (vendeurPhoto.isEmpty) ? const Icon(Icons.person, color: Colors.white, size: 32) : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vendeurNom,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () {
                    if (vendeurWhatsApp.isNotEmpty) {
                      final url = 'https://wa.me/$vendeurWhatsApp';
                      launchUrl(Uri.parse(url));
                    }
                  },
                  child: Text(
                    vendeurWhatsApp.isNotEmpty ? "WhatsApp : $vendeurWhatsApp" : "WhatsApp : Non renseigné",
                    style: const TextStyle(
                        fontSize: 14, color: Colors.blueAccent, decoration: TextDecoration.underline),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildImages() {
    if (widget.images.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 260,
      child: PageView(
        children: widget.images
            .map((img) => ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(img, fit: BoxFit.cover),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildDescription() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        widget.produit['description'] ?? '',
        style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.produit['titre'] ?? 'Détails'),
        backgroundColor: Colors.green[700],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSellerInfo(),
              const SizedBox(height: 8),
              _buildImages(),
              _buildDescription(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}



// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';

// class SimpleProductDetailPage extends StatelessWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;

//   SimpleProductDetailPage({
//     required this.produit,
//     required this.images,
//   });

//   Widget _buildSellerInfo() {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (produit['vendeurPhoto'] != null && produit['vendeurPhoto'] != '')
//                 ? NetworkImage(produit['vendeurPhoto'])
//                 : null,
//             child: (produit['vendeurPhoto'] == null || produit['vendeurPhoto'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   produit['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = produit['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     produit['vendeurWhatsApp'] != null && produit['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${produit['vendeurWhatsApp']}"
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
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         produit['description'] ?? '',
//         style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(produit['titre'] ?? 'Détails'),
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
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // ------------------ Exemple _buildArticleCard ------------------

// Widget _buildArticleCard(BuildContext context, Map<String, dynamic> article) {
//   final List<dynamic>? images = article['imagesUrls'];
//   final List<String> imageList = (images != null) ? images.cast<String>() : [];

//   return GestureDetector(
//     onTap: () {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => SimpleProductDetailPage(
//             produit: article,
//             images: imageList,
//           ),
//         ),
//       );
//     },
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
//             child: imageList.isNotEmpty
//                 ? Image.network(
//                     imageList[0],
//                     height: 140,
//                     width: double.infinity,
//                     fit: BoxFit.cover,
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
//               ],
//             ),
//           ),
//         ],
//       ),
//     ),
//   );
// }



// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';

// class SimpleProductDetailPage extends StatelessWidget {
//   final Map<String, dynamic> produit;
//   final List<String> images;

//   SimpleProductDetailPage({
//     required this.produit,
//     required this.images,
//   });

//   Widget _buildSellerInfo() {
//     return Container(
//       color: Colors.white,
//       padding: const EdgeInsets.all(12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 28,
//             backgroundColor: Colors.green[200],
//             backgroundImage: (produit['vendeurPhoto'] != null && produit['vendeurPhoto'] != '')
//                 ? NetworkImage(produit['vendeurPhoto'])
//                 : null,
//             child: (produit['vendeurPhoto'] == null || produit['vendeurPhoto'] == '')
//                 ? const Icon(Icons.person, color: Colors.white, size: 32)
//                 : null,
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   produit['vendeurNom'] ?? 'Anonyme',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 18,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 GestureDetector(
//                   onTap: () {
//                     final numero = produit['vendeurWhatsApp'];
//                     if (numero != null && numero.toString().isNotEmpty) {
//                       final url = 'https://wa.me/$numero';
//                       launchUrl(Uri.parse(url));
//                     }
//                   },
//                   child: Text(
//                     produit['vendeurWhatsApp'] != null && produit['vendeurWhatsApp'].toString().isNotEmpty
//                         ? "WhatsApp : ${produit['vendeurWhatsApp']}"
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
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Text(
//         produit['description'] ?? '',
//         style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.4),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(produit['titre'] ?? 'Détails'),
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
//               const SizedBox(height: 20),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
