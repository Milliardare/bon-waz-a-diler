// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';

// class AnnonceDetailPage extends StatelessWidget {
//   final dynamic annonce;
//   AnnonceDetailPage({required this.annonce});

//   void _openWhatsApp(String phone) async {
//     final Uri url = Uri.parse("https://wa.me/$phone");
//     if (await canLaunchUrl(url)) {
//       await launchUrl(url, mode: LaunchMode.externalApplication);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(annonce['titre']), backgroundColor: Colors.green),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             Image.network(annonce['photoUrl']),
//             Padding(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text("${annonce['prix']} FCFA", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
//                   SizedBox(height: 10),
//                   Text("Ville : ${annonce['ville']}"),
//                   SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: () => _openWhatsApp(annonce['whatsapp']),
//                     icon: Icon(Icons.message),
//                     label: Text("Contacter sur WhatsApp"),
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                   )
//                 ],
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
