import 'package:cloud_firestore/cloud_firestore.dart';

class DanioVial {
  final String id;
  final String tipo; // <- esto es lo que usas en las pantallas
  final String severidad;
  final String descripcion;
  final double? lat; // pueden ser nulos
  final double? lng;
  final DateTime fecha;
  final String userId;

  DanioVial({
    required this.id,
    required this.tipo,
    required this.severidad,
    required this.descripcion,
    required this.lat,
    required this.lng,
    required this.fecha,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'severidad': severidad,
      'descripcion': descripcion,
      'lat': lat,
      'lng': lng,
      'fecha': Timestamp.fromDate(fecha),
      'userId': userId,
    };
  }

  /// Para cuando traemos el mapa del doc (en `home_page.dart`)
  factory DanioVial.fromMap(String id, Map<String, dynamic> data) {
    return DanioVial(
      id: id,
      tipo: (data['tipo'] ?? '') as String,
      severidad: (data['severidad'] ?? '') as String,
      descripcion: (data['descripcion'] ?? '') as String,
      lat: (data['lat'] as num?)?.toDouble(),
      lng: (data['lng'] as num?)?.toDouble(),
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userId: (data['userId'] ?? '') as String,
    );
  }

  /// Para el converter de Firestore (`danios_service.dart`)
  factory DanioVial.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return DanioVial.fromMap(doc.id, data);
  }
}
