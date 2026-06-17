import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cotizacion_model.dart';

abstract class CotizacionDatasource {
  Future<void> guardarCotizacion(CotizacionModel cotizacion);

  Future<List<CotizacionModel>> obtenerHistorial();
}

class CotizacionDatasourceImpl implements CotizacionDatasource {
  final FirebaseFirestore firestore;

  CotizacionDatasourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _collection =>
      firestore.collection('cotizaciones');

  @override
  Future<void> guardarCotizacion(CotizacionModel cotizacion) async {
    final data = cotizacion.toFirestore();

    if (cotizacion.id.trim().isEmpty) {
      await _collection.add(data);
    } else {
      await _collection.doc(cotizacion.id).set(data);
    }
  }

  @override
  Future<List<CotizacionModel>> obtenerHistorial() async {
    final snapshot = await _collection
        .orderBy('createdAt', descending: true)
        .limit(30)
        .get();

    return snapshot.docs.map(CotizacionModel.fromFirestore).toList();
  }
}
