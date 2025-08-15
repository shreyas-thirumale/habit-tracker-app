import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TreatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser!.uid;

  /// Ensure user document exists
  Future<void> createUserDocument() async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    if (!doc.exists) {
      await _firestore.collection('users').doc(_userId).set({
        'treatCurrency': 0,
        'xp': 0,
        'level': 1,
      });
    } else {
      final data = doc.data()!;
      if (!data.containsKey('treatCurrency') ||
          !data.containsKey('xp') ||
          !data.containsKey('level')) {
        await _firestore.collection('users').doc(_userId).set({
          'treatCurrency': data['treatCurrency'] ?? 0,
          'xp': data['xp'] ?? 0,
          'level': data['level'] ?? 0,
        }, SetOptions(merge: true));
      }
    }
  }

  /// Treats
  Future<int?> getTreats() async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    return doc.data()?['treatCurrency'] ?? 0;
  }

  Future<void> setTreats(int treats) async {
    await _firestore.collection('users').doc(_userId).set({
      'treatCurrency': treats,
    }, SetOptions(merge: true));
  }

  Future<void> incrementTreats(int amount) async {
    final current = await getTreats() ?? 0;
    await setTreats((current + amount).clamp(0, 999999));
  }

  /// XP
  Future<int?> getXP() async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    return doc.data()?['xp'] ?? 0;
  }

  Future<void> setXP(int xp) async {
    await _firestore.collection('users').doc(_userId).set({
      'xp': xp,
    }, SetOptions(merge: true));
  }

  Future<void> incrementXP(int amount) async {
    final current = await getXP() ?? 0;
    await setXP((current + amount).clamp(0, 999999));
  }

  /// Level (starts at 0)
  Future<int?> getLevel() async {
    final doc = await _firestore.collection('users').doc(_userId).get();
    return doc.data()?['level'] ?? 0;
  }

  Future<void> setLevel(int level) async {
    await _firestore.collection('users').doc(_userId).set({
      'level': level,
    }, SetOptions(merge: true));
  }
}
