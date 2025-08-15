import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TreatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser!.uid;

  Future<void> createUserDocument() async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    if (!doc.exists || !doc.data()!.containsKey('treatCurrency')) {
      await _firestore.collection('users').doc(_userId).set({
        'treatCurrency': 0,
      }, SetOptions(merge: true));
    }
  }

  Future<int?> getTreats() async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    if (doc.exists && doc.data()!.containsKey('treatCurrency')) {
      return doc['treatCurrency'] as int;
    }
    return 0;
  }

  Future<void> setTreats(int treats) async {
    await _firestore.collection('users').doc(_userId).set({
      'treatCurrency': treats,
    }, SetOptions(merge: true));
  }

  Future<void> incrementTreats(int amount) async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    int currentTreats = 0;

    if (doc.exists && doc.data()!.containsKey('treatCurrency')) {
      currentTreats = doc['treatCurrency'] as int;
    }

    int newAmount = currentTreats + amount;
    if (newAmount < 0) {
      newAmount = 0;
    }

    await _firestore.collection('users').doc(_userId).set({
      'treatCurrency': newAmount,
    }, SetOptions(merge: true));
  }
}
