import 'package:flutter/material.dart';

class VipOptionsPage extends StatelessWidget {
  final String categorie;

  VipOptionsPage({required this.categorie});

  @override
  Widget build(BuildContext context) {
    // Vérifier si la catégorie est spéciale
    bool isSpecial = categorie == "Immobiliers" || categorie == "Automobile & Moto";

    // Définir les prix selon la catégorie
    final options = [
      {"label": "1 heure", "price": isSpecial ? 2000 : 500},
      {"label": "8 heures", "price": isSpecial ? 7000 : 2000},
      {"label": "1 jour", "price": isSpecial ? 15000 : 5000},
      {"label": "3 jours", "price": isSpecial ? 35000 : 12000},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Options VIP"),
        backgroundColor: Colors.blue.shade300,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: options.length,
        itemBuilder: (context, index) {
          final opt = options[index];
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.star, color: Colors.amber),
              title: Text("${opt["label"]}"),
              subtitle: Text("Prix: ${opt["price"]} FCFA"),
              trailing: ElevatedButton(
                onPressed: () {
                  // TODO: Appeler ton backend Airtel Money pour lancer le paiement
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Paiement lancé pour ${opt["label"]}")),
                  );
                },
                child: const Text("Acheter"),
              ),
            ),
          );
        },
      ),
    );
  }
}
