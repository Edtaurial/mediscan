import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SuiviService {
  static final _db = FirebaseFirestore.instance;

  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static Future<void> sauvegarderConstante({
  required String type,
  required double valeur,
  required String unite,
}) async {
  try {
    print('Sauvegarde: $type = $valeur $unite pour $_uid');
    await _db
        .collection('users')
        .doc(_uid)
        .collection('constantes')
        .add({
      'type': type,
      'valeur': valeur,
      'unite': unite,
      'date': Timestamp.now(),
    });
    print('Sauvegarde réussie !');
  } catch (e) {
    print('Erreur Firestore: $e');
  }
}

  static Stream<List<Map<String, dynamic>>> ecouterConstantes(String type) {
    return _db
        .collection('users')
        .doc(_uid)
        .collection('constantes')
        .where('type', isEqualTo: type)
        .orderBy('date', descending: false)
        .limitToLast(7)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }
}