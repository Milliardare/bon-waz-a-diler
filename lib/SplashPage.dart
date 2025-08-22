import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'loginPage.dart';
import 'profilePage.dart';
import 'marketplacePage.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkUserAndNavigate();
  }

  Future<void> _checkUserAndNavigate() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Pas connecté → LoginPage
      _navigateTo( LoginPage());
      return;
    }

    final doc = await FirebaseFirestore.instance.collection('utilisateurs').doc(user.uid).get();

    if (doc.exists && (doc.data()?['profilComplet'] == true)) {
      // Profil complet → Marketplace
      _navigateTo( MarketplacePage());
    } else {
      // Profil incomplet → ProfilePage
      _navigateTo( ProfilePage());
    }
  }

  void _navigateTo(Widget page) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: Colors.green.shade700),
      ),
    );
  }
}
