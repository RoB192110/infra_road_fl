import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/danio_vial.dart';

class DaniosService {
  DaniosService._();
  static final instance = DaniosService._();

  final _col = FirebaseFirestore.instance
      .collection('danios_viales')
      .withConverter<DanioVial>(
        fromFirestore: (snap, _) => DanioVial.fromDoc(snap),
        toFirestore: (danio, _) => danio.toMap(),
      );

  Future<void> crearDanio(DanioVial danio) async {
    await _col.add(danio);
  }

  Future<void> actualizarDanio(DanioVial danio) async {
    await _col.doc(danio.id).set(danio);
  }

  Future<void> eliminarDanio(String id) async {
    await _col.doc(id).delete();
  }

  Stream<List<DanioVial>> streamDaniosUsuario(String userId) {
    return _col
        .where('userId', isEqualTo: userId)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((e) => e.data()).toList());
  }
}
